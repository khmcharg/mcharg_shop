#!/bin/bash
# 1. Force register Ruby 3.4
sudo update-alternatives --install /usr/bin/ruby ruby /opt/elasticbeanstalk/lib/ruby/bin/ruby 100
sudo update-alternatives --install /usr/bin/bundle bundle /opt/elasticbeanstalk/lib/ruby/bin/bundle 100
sudo update-alternatives --install /usr/bin/gem gem /opt/elasticbeanstalk/lib/ruby/bin/gem 100

# 2. Hard-set the priority
sudo update-alternatives --set ruby /opt/elasticbeanstalk/lib/ruby/bin/ruby
sudo update-alternatives --set bundle /opt/elasticbeanstalk/lib/ruby/bin/bundle
sudo update-alternatives --set gem /opt/elasticbeanstalk/lib/ruby/bin/gem

# 3. Double-check for the Bundler gem itself
/opt/elasticbeanstalk/lib/ruby/bin/gem install bundler