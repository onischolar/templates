#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=467.7pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let title=g("title")
  let main-title="教育部中外人文交流中心与文化旅游行业中外人文交流研究院“区域国别与文化旅游中外人文交流”专项课题申报工作专项研究课题活页（2027年度）"
  set document(title:if title in ("",none){main-title}else{title},author:())
  set page(paper:"a4",margin:(left:63.8pt,right:63.8pt,top:72.8pt,bottom:71pt),header:none,
    footer:context {place(top+left,dx:315.5pt,dy:-17.1pt,text(font:latin-serif,size:9pt,counter(page).display("1")))})
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:17.7pt,spacing:17.7pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:12pt)
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let fixed(h,b,a:left+top)=block(width:100%,height:h,above:0pt,below:0pt,align(a,b))
  let label(b)=text(size:11pt,weight:"bold",b)
  let compact(b)={set text(size:11pt);set par(leading:4pt,spacing:4pt);b}
  let hrow(b,h,colspan:1,a:center+horizon)=table.cell(colspan:colspan,align:a,inset:(x:5.4pt,y:4pt),
    layout(size=>block(width:100%,height:calc.max(h - 8pt,measure(block(width:size.width,compact(b))).height),above:0pt,below:0pt,align(a,compact(b)))))
  let val(k)=if g(k)==none{[]}else{g(k)}
  let has(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}else{s(k) not in ([],none) and measure(block(width:W - 10.8pt,s(k))).height > .1pt}
  let hd(t)=block(width:100%,height:31.2pt,above:0pt,below:0pt,sticky:true,inset:(left:26.3pt,top:4pt),text(font:hei,size:15pt,t))
  let outer=1.5pt
  let frame(b,h:auto,atleast:0pt)=block(width:W,height:h,breakable:h==auto,above:0pt,below:0pt,inset:(x:5.4pt,top:4pt,bottom:6.8pt),stroke:outer,{
    if atleast>0pt {block(width:100%,height:calc.max(atleast,measure(block(width:W - 10.8pt,b)).height),above:0pt,below:0pt,b)} else {b}
  })
  let atext=if has("abstract"){compact(s("abstract"))}else{[]}
  let abstract-h=calc.max(120.3pt,measure(block(width:360pt,atext)).height+14pt)
  let info=table(columns:(90.15pt,83.85pt,77.85pt,0.3pt,61.55pt,58.5pt,89.8pt),stroke:.5pt,inset:0pt,
    hrow(label([课题名称]),31.2pt),hrow(val("title"),31.2pt,colspan:6,a:left+horizon),
    hrow(label([课题类别]),31.2pt),hrow(label([一般课题]),31.2pt,colspan:3),hrow(label([经费来源]),31.2pt),hrow(label([自筹]),31.2pt,colspan:2),
    hrow(label([申请人职称]),31.5pt),hrow(val("academic_rank"),31.5pt),hrow(label([最后学位]),31.5pt),hrow(val("highest_degree"),31.5pt,colspan:2),hrow(label([专业领域]),31.5pt),hrow(val("field"),31.5pt,a:left+horizon),
    hrow(label([预期成果类型]),31.5pt),hrow(val("output_type"),31.5pt,colspan:2,a:left+horizon),hrow(label([预计完成时间]),31.5pt,colspan:3),hrow(val("end_date"),31.5pt),
    table.cell(align:center+horizon,fixed(abstract-h,{set par(leading:18.7pt,spacing:18.7pt);label([#h(14pt)课题摘要#linebreak()（简介）#linebreak()限500字以内])},a:center+horizon)),
    table.cell(colspan:6,align:left+top,inset:(x:5.4pt,y:5.4pt),atext))
  block(width:100%,height:27.2pt,above:0pt,below:0pt,inset:(left:26.3pt,top:3.2pt),text(font:song,size:14pt,weight:"bold")[附件2])
  fixed(92.6pt,text(font:song,size:14pt,weight:"bold",[教育部中外人文交流中心与文化旅游行业中外人文交流研究院“区#linebreak()域国别与文化旅游中外人文交流”专项课题申报工作专项研究课题#linebreak()活页（2027 年度）]),a:center+top)
  hd([一、课题基本信息数据表])
  align(center,block(width:462pt,above:0pt,below:0pt,stroke:outer,breakable:false,info))
  v(17.6pt)
  hd([二、课题设计论证])
  let design=(
    ("1.","选题依据","国内外相关研究的学术史梳理、研究动态及评价；本项目的学术价值和应用价值等。","rationale"),
    ("2.","研究内容","本课题的研究对象、主要目标、总体框架、重点难点等。","body"),
    ("3.","思路方法","本课题研究的基本思路、研究方法、可行性等。","methods"),
    ("4.","创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。","innovation"),
    ("5.","预期成果","成果形式、使用去向及预期社会效益等。","outcomes"),
    ("6.","参考文献","开展本课题研究的主要中外参考文献。","bibliography"),
  )
  let support=(
    ("1.","学术简历","课题申请人的主要学术简历、学术兼职，在相关研究领域的学术积累和贡献等；","academic-cv"),
    ("2.","研究基础","课题申请人和参加人员的前期相关研究成果或开展研究所具备的专业背景和研究能力。","research-basis"),
    ("3.","条件保障","完成本课题研究的时间保证、资料设备等科研条件。","conditions"),
  )
  let joined(items)=for (n,t,d,k) in items {
    if has(k) {
      heading([#n#t：],level:2,numbering:none,outlined:false)
      if k=="bibliography"{render-bib(s(k),size:12pt,leading:17.7pt)}else{s(k)}
    } else {
      [#strong([#n#t：])#d]
      parbreak()
    }
  }
  let filled=has("abstract") or has("schedule") or design.any(e=>has(e.last())) or support.any(e=>has(e.last()))
  if not filled {
    frame(joined(design),h:239.1pt)
    pagebreak()
    frame([],h:31.2pt)
  }else{
    frame(joined(design))
  }
  hd([三、课题研究计划和进度])
  v(11.6pt)
  if has("schedule"){frame(s("schedule"))}else{frame([],h:179.7pt)}
  hd([四、研究基础和条件保障])
  let prompts={text(size:11pt,weight:"bold")[本表参照以下提纲撰写，要求填写内容真实准确。];parbreak();joined(support)}
  if support.any(e=>has(e.last())){frame(prompts)}else if filled{frame(prompts,atleast:167pt)}else{frame(prompts,h:328.2pt)}
  v(6pt)
  pad(left:26.3pt,block(width:415.1pt,breakable:false,above:0pt,below:0pt,inset:(left:0pt),{
    set text(font:song,size:10.5pt);set par(leading:2.7pt,spacing:2.7pt)
    [注：1.《论证活页》文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。2.前期相关研究成果只能填写成果名称、成果形式（如论文、研究报告等）、成果数量，不得填写成果作者、单位、刊物或出版社名称、发表或出版时间等信息。3.项目申请人主持或参加的与本课题研究无关的成果不能填写。课题申请人和参加者的成果要分开填写。4.课题申请人的前期研究成果不列入参考文献。论证活页4000字以内，包括前期成果和参考文献字数。]
  }))
}
