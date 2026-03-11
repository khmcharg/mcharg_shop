#!/bin/bash
# Force system links to point to Ruby 3.4
sudo ln -sf /opt/elasticbeanstalk/lib/ruby/bin/ruby /usr/bin/ruby
sudo ln -sf /opt/elasticbeanstalk/lib/ruby/bin/bundle /usr/bin/bundle
sudo ln -sf /opt/elasticbeanstalk/lib/ruby/bin/gem /usr/bin/gem

# Ensure the installer has correct permissions
sudo chmod +x /opt/elasticbeanstalk/lib/ruby/bin/ruby
sudo chmod +x /opt/elasticbeanstalk/lib/ruby/bin/bundle