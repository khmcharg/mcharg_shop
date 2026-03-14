import { BrowserRouter as Router, Routes, Route, Link, useNavigate, useParams } from 'react-router-dom';
import React, { useState, useEffect } from 'react';
import { ShoppingCart, Plus, Minus, Search, User, Menu, X } from 'lucide-react';
import './App.css';
import logoImage from './assets/images/logo.png';

function App() {
  const [products, setProducts] = useState([]);
  const [cart, setCart] = useState([]);
  const [searchTerm, setSearchTerm] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [isCartOpen, setIsCartOpen] = useState(false);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [productImages, setProductImages] = useState({});
  const [checkoutMessage, setCheckoutMessage] = useState('');
  const [guestToken, setGuestToken] = useState(() => localStorage.getItem('guestToken') || null);
  const [userEmail, setUserEmail] = useState(() => localStorage.getItem('userEmail') || '');
  
  // Authentication state
  const [isLoggedIn, setIsLoggedIn] = useState(() => Boolean(localStorage.getItem('token')));
  const [showLogin, setShowLogin] = useState(false);
  const [loginForm, setLoginForm] = useState({ email: '', password: '' });
  const [loginError, setLoginError] = useState('');
  const [showRegister, setShowRegister] = useState(false);
  const [isVerifying, setIsVerifying] = useState(false);
  const [verificationCode, setVerificationCode] = useState('');
  const [registerForm, setRegisterForm] = useState({ 
    email: '', name: '', password: '', password_confirmation: '' 
  });

  const API_BASE_URL = 'http://127.0.0.1:3000/api/v1';

  // --- IMAGE & DATA FETCHING ---
  const importImage = async (imageName) => {
    try {
      const image = await import(`./assets/images/${imageName}`);
      return image.default;
    } catch (error) {
      return "https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=300&h=400&fit=crop";
    }
  };
  const handleLogout = () => {
    localStorage.removeItem('token'); // Delete the key
    setIsLoggedIn(false);
    setCart([]); // Clear local cart state
  };

  const handleLogin = async (e) => {
    e.preventDefault();

    if (!loginForm.email) {
      setLoginError('Please enter your email.');
      return;
    }

    if (!isVerifying) {
      const response = await fetch(`${API_BASE_URL}/request_code`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: loginForm.email })
      });

      if (response.ok) {
        setIsVerifying(true);
        setLoginError('Verification code sent to your email. Enter it below.');
      } else {
        const data = await response.json();
        setLoginError(data.error || 'Unable to send verification code.');
      }
    } else {
      if (!/^[0-9]{6}$/.test(verificationCode)) {
        setLoginError('Please enter the 6-digit verification code.');
        return;
      }

      const response = await fetch(`${API_BASE_URL}/login_with_code`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email: loginForm.email, code: verificationCode })
      });

      const data = await response.json();
      if (response.ok) {
        localStorage.setItem('token', data.token);
        setUserEmail(data.user?.email || loginForm.email);
        localStorage.setItem('userEmail', data.user?.email || loginForm.email);
        setIsLoggedIn(true);
        setShowLogin(false);
        setIsVerifying(false);
        setLoginError('');
        setVerificationCode('');
        setLoginForm({ email: '', password: '' });
      } else {
        setLoginError(data.error || 'Invalid verification code.');
      }
    }
  };

  useEffect(() => {
    if (!guestToken) {
      const token = window.crypto.randomUUID();
      setGuestToken(token);
      localStorage.setItem('guestToken', token);
    }

    const fetchData = async () => {
      setLoading(true);
      try {
        const [catRes, prodRes] = await Promise.all([
          fetch(`${API_BASE_URL}/categories`),
          fetch(`${API_BASE_URL}/products`)
        ]);
        if (catRes.ok) {
          const catData = await catRes.json();
          setCategories([{ id: 'all', name: 'All Products' }, ...catData.map(c => ({ id: c.slug, name: c.name }))]);
        }
        if (prodRes.ok) {
          const prodData = await prodRes.json();
          const pList = prodData.products || prodData;
          setProducts(pList);
          
          // Load images
          const imagePromises = pList.map(async (p) => ({ id: p.id, url: await importImage(`product${p.id}.jpg`) }));
          const loaded = await Promise.all(imagePromises);
          setProductImages(loaded.reduce((acc, { id, url }) => ({ ...acc, [id]: url }), {}));
        }
      } catch (err) { console.error(err); }
      finally { setLoading(false); }
    };
    fetchData();
  }, []);

  const handleRegister = async (e) => {
    e.preventDefault();

    if (!registerForm.email || !registerForm.password || !registerForm.password_confirmation || !registerForm.name) {
      setLoginError('Please complete all registration fields.');
      return;
    }

    if (registerForm.password !== registerForm.password_confirmation) {
      setLoginError('Password and confirmation must match.');
      return;
    }

    try {
      const response = await fetch(`${API_BASE_URL}/register`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ user: registerForm })
      });

      const data = await response.json();

      if (response.ok) {
        // Registration now requires email verification via code.
        setLoginForm({ ...loginForm, email: registerForm.email });
        setShowRegister(false);
        setIsVerifying(true);
        setLoginError('Account created. Enter the verification code sent to your email.');
        setRegisterForm({ email: '', name: '', password: '', password_confirmation: '' });
      } else {
        setLoginError(data.errors ? data.errors.join(', ') : data.error || 'Registration failed');
      }
    } catch (err) {
      console.error('Registration failed:', err);
      setLoginError('Registration failed due to a network error.');
    }
  };

  const fetchWithAuth = async (url, options = {}) => {
    const token = localStorage.getItem('token');

    const headers = {
      'Content-Type': 'application/json',
      ...options.headers,
    };

    // If a token exists, add it to the request headers
    if (token) {
      headers['Authorization'] = `Bearer ${token}`;
    } else {
      console.warn('fetchWithAuth: no token found in localStorage');
    }

    return fetch(url, { ...options, headers });
  };

  // --- CART FUNCTIONS ---
  const addToCart = async (product) => {
    const token = localStorage.getItem('token'); // Grab the saved key

    if (!guestToken) {
      const tokenValue = window.crypto.randomUUID();
      setGuestToken(tokenValue);
      localStorage.setItem('guestToken', tokenValue);
    }

    const response = await fetch(`${API_BASE_URL}/cart_items`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        ...(token ? { 'Authorization': `Bearer ${token}` } : {})
      },
      body: JSON.stringify({
        cart_item: { product_id: product.id, quantity: 1 },
        guest_token: guestToken || localStorage.getItem('guestToken')
      })
    });
  
    if (response.ok) {
      const newItem = await response.json();
      setCart(prev => [...prev, newItem]);
      setIsCartOpen(true);

      if (newItem.guest_token) {
        setGuestToken(newItem.guest_token);
        localStorage.setItem('guestToken', newItem.guest_token);
      }
    }
  };

  const handleCheckout = async () => {
    setCheckoutMessage('');

    if (cart.length === 0) {
      setCheckoutMessage('Your cart is empty. Add a product first.');
      return;
    }

    const token = localStorage.getItem('token');
    if (!token) {
      setIsLoggedIn(false);
      setCheckoutMessage('Login token missing. Please log in again.');
      return;
    }

    if (!isLoggedIn) {
      setCheckoutMessage('You must be logged in to complete checkout.');
      return;
    }

    const response = await fetchWithAuth(`${API_BASE_URL}/orders`, {
      method: 'POST',
      body: JSON.stringify({
        order: {
          shipping_address: 'n/a',
          payment_method: 'none',
          total_amount: cartTotal,
          guest_token: guestToken,
          email: userEmail || undefined
        }
      })
    });

    const data = await response.json();

    if (response.ok) {
      setCart([]);
      setIsCartOpen(false);
      setCheckoutMessage(`Order placed! ${data.message || 'Receipt sent to email.'}`);
    } else {
      setCheckoutMessage(data.errors ? data.errors.join(', ') : 'Checkout failed.');
    }
  };

  const updateQuantity = (id, q) => {
    if (q < 1) return removeFromCart(id);
    setCart(prev => prev.map(i => i.id === id ? { ...i, quantity: q } : i));
  };

  const removeFromCart = (id) => setCart(prev => prev.filter(i => i.id !== id));
  
  const cartTotal = cart.reduce((total, item) => total + ((item.product?.price || 0) * item.quantity), 0);
  const cartItemCount = cart.reduce((total, item) => total + item.quantity, 0);

  // --- SUB-COMPONENTS ---
  const ProductDetail = () => {
    const { id } = useParams();
    const navigate = useNavigate();
    const product = products.find(p => p.id === parseInt(id));
    if (!product) return <div className="p-20 text-center">Product not found.</div>;

    return (
      <div className="max-w-7xl mx-auto px-4 py-8">
        <button onClick={() => navigate(-1)} className="mb-6 text-blue-600 hover:underline">← Back to Search</button>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-12 bg-white p-8 rounded-2xl shadow-sm border">
          <div className="aspect-[3/4] rounded-xl overflow-hidden bg-gray-100">
            <img src={productImages[product.id]} alt={product.name} className="w-full h-full object-cover" />
          </div>
          <div className="flex flex-col justify-center">
            <span className="text-sm text-blue-600 font-bold uppercase tracking-widest">{product.category}</span>
            <h1 className="text-4xl font-bold text-gray-900 mt-2">{product.name}</h1>
            <p className="text-3xl font-bold text-gray-900 mt-4">${Number(product.price).toFixed(2)}</p>
            <p className="text-gray-600 mt-6 leading-relaxed">{product.description}</p>
            <button onClick={() => addToCart(product)} className="mt-8 bg-black text-white px-12 py-4 rounded-xl font-bold hover:bg-gray-800 transition-colors">Add to Cart</button>
          </div>
        </div>
      </div>
    );
  };

  const ProductGrid = () => {
    const filtered = products.filter(p => 
      p.name.toLowerCase().includes(searchTerm.toLowerCase()) && 
      (selectedCategory === 'all' || p.category === selectedCategory)
    );

    return (
      <>
        <nav className="bg-[#252f3d] sticky top-16 z-40">
          <div className="max-w-7xl mx-auto px-4 flex space-x-4 overflow-x-auto py-2">
            {categories.map(cat => (
              <button key={cat.id} onClick={() => setSelectedCategory(cat.id)}
                className={`px-3 py-1 text-sm font-bold rounded whitespace-nowrap ${selectedCategory === cat.id ? 'bg-white text-black' : 'text-white hover:bg-gray-700'}`}>
                {cat.name}
              </button>
            ))}
          </div>
        </nav>
        <main className="max-w-7xl mx-auto px-4 py-8">
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
            {filtered.map(product => (
              <div key={product.id} className="bg-white rounded-lg shadow-sm border overflow-hidden hover:shadow-md transition-shadow">
                <Link to={`/product/${product.id}`}>
                  <div className="aspect-[3/4] bg-gray-100 overflow-hidden">
                    <img src={productImages[product.id]} alt={product.name} className="w-full h-full object-cover hover:scale-110 transition-transform duration-500" />
                  </div>
                </Link>
                <div className="p-4">
                  <h3 className="font-semibold text-gray-900 truncate">{product.name}</h3>
                  <div className="mt-4 flex items-center justify-between">
                    <span className="text-xl font-bold">${Number(product.price).toFixed(2)}</span>
                    <button onClick={() => addToCart(product)} className="bg-blue-600 text-white px-3 py-1.5 rounded-md hover:bg-blue-700 text-sm">Add to Cart</button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </main>
      </>
    );
  };

  if (loading) return <div className="min-h-screen flex items-center justify-center"><div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div></div>;

  return (
    <Router>
      <div className="min-h-screen bg-gray-50">
        {/* Header */}
        <header className="bg-black shadow-sm sticky top-0 z-50">
          <div className="flex items-center h-16 px-4 max-w-7xl mx-auto">
            <Link to="/" onClick={() => {setSelectedCategory('all'); setSearchTerm('');}} className="flex-shrink-0">
              <img src={logoImage} alt="Logo" className="h-10 w-auto" />
            </Link>
            <div className="flex-1 px-8 hidden md:block">
              <div className="relative max-w-xl mx-auto">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-gray-400" size={18} />
                <input type="text" placeholder="Search..." value={searchTerm} onChange={(e) => setSearchTerm(e.target.value)}
                  className="w-full pl-10 pr-4 py-2 bg-gray-100 rounded-lg focus:ring-2 focus:ring-blue-500 border-none" />
              </div>
            </div>
            <div className="flex items-center space-x-4 text-white">
              {isLoggedIn ? (
                // Show Logout button if the user has a valid token
                <button onClick={handleLogout} className="flex items-center space-x-1 hover:text-blue-400">
                  <User size={24} /> <span>Logout</span>
                </button>
              ) : (
                // Show Login / Create account buttons when signed out
                <>
                  <button onClick={() => { setShowLogin(true); setShowRegister(false); setIsVerifying(false); setLoginError(''); setVerificationCode(''); }} className="flex items-center space-x-1 hover:text-blue-400">
                    <User size={24} /> <span>Login</span>
                  </button>
                  <button onClick={() => { setShowLogin(true); setShowRegister(true); setIsVerifying(false); setLoginError(''); setVerificationCode(''); }} className="flex items-center space-x-1 hover:text-blue-400">
                    <span>Create Account</span>
                  </button>
                </>
              )}
              <button onClick={() => setIsCartOpen(true)} className="relative hover:text-blue-400">
                <ShoppingCart size={24} />
                {cartItemCount > 0 && <span className="absolute -top-2 -right-2 bg-blue-600 text-[10px] rounded-full h-5 w-5 flex items-center justify-center">{cartItemCount}</span>}
              </button>
            </div>
          </div>
        </header>

        <Routes>
          <Route path="/" element={<ProductGrid />} />
          <Route path="/product/:id" element={<ProductDetail />} />
        </Routes>

        {/* Cart Side Panel */}
        {isCartOpen && (
          <div className="fixed inset-0 z-[100]">
            <div className="absolute inset-0 bg-black/50" onClick={() => setIsCartOpen(false)} />
            <div className="absolute right-0 top-0 h-full w-full max-w-md bg-white p-6 shadow-xl">
              <div className="flex justify-between items-center mb-6">
                <h2 className="text-2xl font-bold">Cart</h2>
                <button onClick={() => setIsCartOpen(false)}><X size={24} /></button>
              </div>
              <div className="flex-1 overflow-y-auto space-y-4 h-[calc(100vh-250px)]">
                {cart.map(item => (
                  <div key={item.id} className="flex space-x-4 p-3 border rounded-xl">
                    <div className="w-16 aspect-[3/4] bg-gray-100 rounded overflow-hidden">
                      <img src={productImages[item.product?.id]} className="w-full h-full object-cover" alt={item.product?.name || 'Product'} />
                    </div>
                    <div className="flex-1">
                      <h4 className="font-bold">{item.product?.name || 'Unnamed Product'}</h4>
                      <p className="text-blue-600 font-bold">${Number(item.product?.price || 0).toFixed(2)}</p>
                      <div className="flex items-center space-x-2 mt-2">
                        <button onClick={() => updateQuantity(item.id, item.quantity - 1)} className="p-1 border rounded"><Minus size={12}/></button>
                        <span>{item.quantity}</span>
                        <button onClick={() => updateQuantity(item.id, item.quantity + 1)} className="p-1 border rounded"><Plus size={12}/></button>
                      </div>
                    </div>
                    <button onClick={() => removeFromCart(item.id)} className="text-gray-400 hover:text-red-500"><X size={20}/></button>
                  </div>
                ))}
              </div>
              {checkoutMessage && (
                <div className="mb-4 p-2 rounded-md bg-blue-100 text-blue-800 font-medium">{checkoutMessage}</div>
              )}
              {cart.length > 0 && (
                <div className="mt-6 pt-6 border-t">
                  <div className="flex justify-between text-2xl font-bold mb-4"><span>Total:</span><span>${cartTotal.toFixed(2)}</span></div>
                  <button onClick={handleCheckout} className="w-full bg-black text-white py-4 rounded-xl font-bold">Checkout</button>
                </div>
              )}
            </div>
          </div>
        )}

        {/* --- LOGIN MODAL --- */}
        {showLogin && (
          <div className="fixed inset-0 z-[110] flex items-center justify-center bg-black/50">
            <div className="bg-white p-8 rounded-2xl w-full max-w-md relative">
            {loginError && <p className="text-red-500 text-sm mb-2">{loginError}</p>}
              <button onClick={() => setShowLogin(false)} className="absolute top-4 right-4"><X size={24}/></button>
              
              {/* Toggle between Login and Register header */}
              <h2 className="text-2xl font-bold mb-6">{showRegister ? 'Create Account' : 'Login'}</h2>

              <form onSubmit={showRegister ? handleRegister : handleLogin}>
                <input 
                  type="email" 
                  placeholder="Email" 
                  className="w-full p-3 border rounded-lg mb-4"
                  value={showRegister ? registerForm.email : loginForm.email}
                  onChange={(e) => showRegister ? setRegisterForm({...registerForm, email: e.target.value}) : setLoginForm({...loginForm, email: e.target.value})}
                  required
                />

                {showRegister && (
                  <>
                    <input
                      type="text"
                      placeholder="Full Name"
                      className="w-full p-3 border rounded-lg mb-4"
                      value={registerForm.name}
                      onChange={(e) => setRegisterForm({...registerForm, name: e.target.value})}
                      required
                    />
                    <input 
                      type="password" 
                      placeholder="Password" 
                      className="w-full p-3 border rounded-lg mb-4"
                      value={registerForm.password}
                      onChange={(e) => setRegisterForm({...registerForm, password: e.target.value})}
                      required
                    />
                    <input 
                      type="password" 
                      placeholder="Confirm Password" 
                      className="w-full p-3 border rounded-lg mb-4"
                      value={registerForm.password_confirmation}
                      onChange={(e) => setRegisterForm({...registerForm, password_confirmation: e.target.value})}
                      required
                    />
                  </>
                )}

                {!showRegister && (
                  <>
                    {isVerifying ? (
                      <input
                        type="text"
                        maxLength={6}
                        placeholder="Verification Code"
                        className="w-full p-3 border rounded-lg mb-4"
                        value={verificationCode}
                        onChange={(e) => setVerificationCode(e.target.value)}
                        required
                      />
                    ) : (
                      <p className="text-sm text-gray-500 mb-4">Enter your email, then click Send Code. Check your email for the 6-digit code.</p>
                    )}
                  </>
                )}

                <button type="submit" className="w-full bg-black text-white py-3 rounded-lg font-bold mb-4">
                  {showRegister ? 'Sign Up' : isVerifying ? 'Verify & Login' : 'Send Code'}
                </button>
              </form>

              {/* The "Create Account" toggle button */}
              <button 
                onClick={() => { setShowRegister(!showRegister); setIsVerifying(false); setLoginError(''); setVerificationCode(''); }} 
                className="w-full text-blue-600 hover:underline text-sm"
              >
                {showRegister ? 'Already have an account? Login' : 'Need an account? Create one here'}
              </button>
            </div>
          </div>
        )}
      </div>
    </Router>
  );
}

export default App;
