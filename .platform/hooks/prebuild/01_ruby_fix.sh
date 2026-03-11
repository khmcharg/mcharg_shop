#!/bin/bash
# Force Ruby 3.4 to be the default system Ruby
sudo update-alternatives --install /usr/bin/ruby ruby /opt/elasticbeanstalk/lib/ruby/bin/ruby 100
sudo update-alternatives --install /usr/bin/bundle bundle /opt/elasticbeanstalk/lib/ruby/bin/bundle 100
sudo update-alternatives --set ruby /opt/elasticbeanstalk/lib/ruby/bin/ruby
sudo update-alternatives --set bundle /opt/elasticbeanstalk/lib/ruby/bin/bundle