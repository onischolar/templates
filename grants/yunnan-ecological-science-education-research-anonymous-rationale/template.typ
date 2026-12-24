#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=493pt
  let title=meta.at("title",default:"")
  let kind=meta.at("project_category",default:"")
  let get(k)=slots.at(k,default:[])
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let has(k)=if k=="bibliography" {(slots.at("bibliography", default: none) not in (none, [], [ ]))}
    else {get(k) not in ([],none) and measure(block(width:W - 17pt,get(k))).height>.1pt}
  let prompts=(
    ("1.","选题说明","选题所研究的具体问题、研究视角和核心概念（300字以内）。","topic-statement"),
    ("2.","选题依据","国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独到学术价值和应用价值。","rationale"),
    ("3.","研究内容","课题研究的主要目标、重点难点、框架思路、研究计划及其可行性等。（框架思路要列出提纲或目录）","body"),
    ("4.","创新之处","在学术观点、研究方法等方面的特色和创新。","innovation"),
    ("5.","预期成果","成果形式、宣传转化及预期学术价值和预期效益等。（略写）","outcomes"),
    ("6.","参考文献","主要中外参考文献。（略写）","bibliography"),
  )
  let filled=prompts.any(p=>has(p.last())) or has("framework")
  set document(title:if title in (none,""){"云南省生态文明教育、科学教育研究课题申报论证活页"}else{title},author:())
  set page(paper:"a4",margin:(top:104.9pt,bottom:90pt,left:54pt,right:48.3pt),header:none,
    footer:context place(top+left,dx:174.5pt,dy:-18.2pt,text(font:song,size:12pt)[— #counter(page).display("1") —]))
  set text(font:song,size:10.5pt,fill:black,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:20.7pt,spacing:20.7pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:hei,size:10.5pt)
  show heading:set block(sticky:true,above:10.5pt,below:10.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{show grid: g=>block(breakable:false,sticky:true,g);let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  place(top+left,dx:25.4pt,dy:2.8pt,text(font:hei,size:16pt)[附件2])
  place(top+left,dy:52.1pt,block(width:W,above:0pt,below:0pt,align(center,{
    set text(font:song,size:18pt,weight:"bold")
    set par(leading:8pt)
    [云南省生态文明教育、科学教育研究课题#linebreak()申报论证活页]
  })))
  v(128.3pt)
  let lab(b)=block(width:100%,height:31.7pt,above:0pt,below:0pt,align(center+horizon,text(font:song,size:15pt,weight:"bold",b)))
  let tick(k)=text(font:song,size:13pt,if kind==k{[☑]}else{[□]})
  table(columns:(86.15pt,406.85pt),stroke:.5pt,inset:0pt,
    table.cell(align:center+horizon,lab([课题名称])),
    table.cell(align:left+top,inset:(x:5.4pt,y:4pt),{set text(size:14pt);set par(leading:4pt,spacing:4pt);if not (title in (none,"")){title}}),
    table.cell(align:center+horizon,lab([课题类别])),
    table.cell(align:center+horizon,block(width:100%,height:31.7pt,above:0pt,below:0pt,align(center+horizon,
      text(font:fang,size:14pt)[#tick("eco")生态文明教育 #h(42pt) #tick("science")科学教育]))))
  block(width:W,height:if filled{auto}else{318pt},above:0pt,below:0pt,breakable:filled,
    inset:(x:5.4pt,top:8.4pt,bottom:7pt),stroke:(left:.5pt,right:.5pt,bottom:.5pt),{
      h(21pt)
      strong([按照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容祥实，排版规范，5000字以内。])
      parbreak()
      pad(left:12.45pt,right:3.7pt,{
        set par(first-line-indent:0pt,leading:20.7pt,spacing:20.7pt)
        for (n,t,b,k) in prompts {
          if has(k) or (k=="body" and has("framework")) {
            heading([#n \[#t\]],level:1,numbering:none,outlined:false)
            if k=="bibliography"{render-bib(get(k),size:10.5pt,leading:20.7pt)}else{get(k);parbreak()}
            if k=="body" and has("framework"){
              heading([框架思路],level:2,numbering:none,outlined:false)
              get("framework");parbreak()
            }
          } else {
            [#strong([#n \[#t\]])  #b];parbreak()
          }
        }
      })
    })
  v(5pt)
  pad(left:25.4pt,right:18pt,block(above:0pt,below:0pt,breakable:false,{
    set text(font:hei,size:10.5pt)
    set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
    [说明：1. 本表供匿名评审使用。填写此表时不得出现课题申请人和主要参与者姓名、单位名称等信息。课题名称要与《申报书》一致，原则上不加副标题，并且不得出现单位名称等字样。否则取消参评资格。]
    parbreak()
    pad(left:31.5pt,{
      [2. 活页文字表述中不得直接或间接透露个人相关背景资料，否则取消参评资格。]
      parbreak()
      [3. 课题负责人的前期相关研究成果只能填写成果名称、成果形式、成果数量，不得填写成果作者、单位、刊物或出版社名称、发表或出版时间等信息。课题负责人的前期研究成果不列入参考文献。]
      parbreak()
      [4. 本表用A4版面排版，中缝装订。正文请用合适字号行距排版，各级标题可用黑体字。可加页。]
    })
  }))
}
