require 'net/http'

class Minc2jivController < ApplicationController
  
  def convert
    directory = 'public/data/'
    name = ''
    url = URI.parse("http://localhost:3000/manager/content/#{params[:id]}")
    Net::HTTP.start(url.host, url.port) do |http|
      req = Net::HTTP::Get.new(url.path)
      resp = http.request(req)
      name = resp.get_fields('content-disposition')[0].match(/filename="(.+).mnc"/)[1]
      
      path = File.join(directory, name + '.mnc')
      File.open(path, "wb"){|f| f.write(resp.body)}
    end
    
    `public/minc2jiv.pl -output_path public/data public/data/#{name}.mnc`
    Dir.chdir('public/data')
    `tar cf jiv_files.tar #{name}.header #{name}.raw_byte.gz`
    Dir.chdir('../../')    
    send_file 'public/data/jiv_files.tar'
  end
  
  def convert_post
    directory = 'public/data/'
    name = params[:name].match(/(.+).mnc$/)[1]
    
    path = File.join(directory, name + '.mnc')
    File.open(path, "wb"){|f| f.write(params[:content])}
    
    `public/minc2jiv.pl -output_path public/data public/data/#{name}.mnc`
    Dir.chdir('public/data')
    `tar cf jiv_files.tar #{name}.header #{name}.raw_byte.gz`
    Dir.chdir('../../')    
    send_file 'public/data/jiv_files.tar'
  end
  
  def clear_files
    `rm public/data/*`
  end
end
