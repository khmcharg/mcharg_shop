Product.destroy_all
Category.destroy_all

technology = Category.create!(name: "Technology", slug: "Technology")
history = Category.create!(name: "History", slug: "History")
children = Category.create!(name: "Children's", slug: "Children's")
miscellaneous = Category.create!(name: "Miscellaneous", slug: "Miscellaneous")

# Create Products
Product.create!(
  name: "Interesting Stories For Curious People",
  description: "The ultimate guide book for a plethora of interesting facts",
  price: 0.2e2,
  category: history,
  stock_quantity: 50
)
#2
Product.create!(
  name: "Enrique's Journey",
  description: "Enrique, who sets off on a journey alone, braving unimaginable hardship and peril, to find his mother.",
  price:  0.2e2,
  category: children,
  stock_quantity: 50
)
#3
Product.create!(
  name: "The Giver",
  description: "When Jonas turns twelve, he singled out to receive special training from the Giver.",
  price: 0.125e2,
  category: children,
  stock_quantity: 50
)
#4
Product.create!(
  name: "Head First C#",
  description: "Head First C# is a complete learning experience for programming with C#, the .NET Framework, and the Visual Studio IDE",
  price:   0.3e2,
  category: technology,
  stock_quantity: 50
)
#5
Product.create!(
  name: "The Boy Who Harnessed the Wind",
  description: "When William Kamkwamba was a young teen, a terrible famine struck his tiny village in Malawi, Africa",
  price: 0.15e2,
  category: children,
  stock_quantity: 50
)
#6
Product.create!(
  name: "iOS Games by Tutorials",
  description: "Learn how to make iOS games",
  price: 0.2e2,
  category: technology,
  stock_quantity: 50
)
#7
Product.create!(
  name: "iOS Programming The Big Nerd Ranch Guide 6th Edition",
  description: "After completing this book, you will have the know-how and the confidence you need to tackle iOS projects of your own.",
  price: 0.2e2,
  category: technology,
  stock_quantity: 50
)
#8
Product.create!(
  name:  "A Wrinkle in Time",
  description: "It was a dark and stormy night.",
  price: 0.15e2,
  category: children,
  stock_quantity: 50
)
#9
Product.create!(
  name: "Old Yeller",
  description: "An enduring American classic.",
  price: 0.15e2,
  category: children,
  stock_quantity: 50
)
#10
Product.create!(
  name: "The Yom Kippur War: The Epic Encounter That Transformed the Middle East",
  description: "A galvanizing account of the 1973 Yom Kippur War by a journalist who covered it for the Jerusalem Post",
  price: 0.15e2,
  category: history,
  stock_quantity: 50
)


puts "Successfully seeded #{Product.count} products!"
