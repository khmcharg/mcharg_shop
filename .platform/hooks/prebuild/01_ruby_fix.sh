#!/bin/bash
# Force the system to recognize Ruby 3.4 as the primary version
sudo ln -sf /opt/elasticbeanstalk/lib/ruby/bin/ruby /usr/bin/ruby
sudo ln -sf /opt/elasticbeanstalk/lib/ruby/bin/bundle /usr/bin/bundle
sudo ln -sf /opt/elasticbeanstalk/lib/ruby/bin/gem /usr/bin/gem