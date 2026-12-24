#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=504pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let title=g("title")
  let has-bib=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let present(k)=if k=="bibliography" {has-bib} else {s(k) not in ([],none) and measure(block(width:W - 11pt,s(k))).height > 0.1pt}
  let items=(
    ("1.","选题说明","选题所研究的具体问题、研究视角和核心概念（300 字以内）。","topic-statement"),
    ("2.","选题依据","国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是山东省教育教学研究课题同类课题的独到学术价值和应用价值。","rationale"),
    ("3.","研究内容","项目研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）","body"),
    ("4．","创新之处","在学术观点、研究方法等方面的特色和创新。","innovation"),
    ("5．","预期成果","成果形式、宣传转化及预期学术价值和社会效益等。（略写）","outcomes"),
    ("6．","研究基础","综述前期相关研究的核心观点，不得简单罗列研究成果（300 字以内）","research-basis"),
    ("7．","参考文献","开展本项目研究的主要中外参考文献。（略写）","bibliography"),
  )
  let filled=items.any(x=>present(x.last())) or present("framework")
  let raw=g("planned_outputs")
  let data=(if raw==none {""} else {raw}).split("\n").filter(x=>x.match(regex("\\S")) != none).map(x=>x.replace("｜","|").split("|"))
  set document(title:if title in (none,""){"山东省教育教学研究课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.6pt,top:72.3pt,bottom:83pt),header:none,footer-descent:13pt,
    footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading:set text(font:hei,size:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let fixed(t,h,a:center+horizon)=block(width:100%,height:h,above:0pt,below:0pt,align(a,t))
  let name=text(font:hei,size:15pt,[课题名称：#if title!=none{title}])
  let name-h=calc.max(31.7pt,measure(block(width:W - 11pt,name)).height+10.5pt)
  let tab=table(align:left+top,stroke:.5pt,inset:0pt,columns:(46.5pt,198.5pt,69.4pt,72.3pt,117.3pt),
    table.cell(colspan:5,inset:(x:5.5pt),fixed(name,name-h,a:left+horizon)),
    table.header(repeat:true,
      table.cell(colspan:5,fixed(text(font:hei,size:15pt)[预期研究成果],31.7pt)),
      ..([序号],[成果名称],[成果形式],[成果等级],[完成时间]).map(t=>table.cell(inset:(left:5.5pt),fixed(text(t,size:10.5pt),31.7pt,a:left+horizon)))),
    ..range(calc.max(4,data.len())).map(i=>{
      let row=data.at(i,default:())
      (table.cell(inset:(left:5.5pt),fixed(if i < data.len() {str(i+1)} else {[]},28.86pt,a:left+horizon)),
       ..range(4).map(j=>table.cell(align:left+top,inset:(x:5.5pt,y:4pt),row.at(j,default:""))))
    }).flatten())
  let reg=g("register_no")
  place(top+left,dx:44.4pt,dy:10pt,text(size:14pt)[附件 4])
  place(top+left,dx:36.4pt,dy:35.2pt,grid(columns:(47.4pt,110.1pt),align:left+top,
    block(width:100%,height:31.1pt,above:0pt,below:0pt,inset:(left:5.5pt),stroke:(top:1.5pt,left:1.5pt,bottom:.5pt,right:.75pt),align(left+horizon,text(size:10.5pt,weight:"bold")[登记号])),
    block(width:100%,height:31.1pt,above:0pt,below:0pt,stroke:(top:1.5pt,right:1.5pt,bottom:.5pt),align(center+horizon,text(size:10.5pt,if reg==none{[]}else{reg})))))
  place(top+left,dy:94pt,block(width:W,above:0pt,below:0pt,align(center,text(font:zh-serif,size:18pt,weight:"bold")[山东省教育教学研究课题论证活页])))
  v(131.2pt)
  block(above:0pt,below:0pt,breakable:true,tab)
  let lead=[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。本表与《申请书》表四内容一致，总字数不超过 7000 字。本表供匿名评审使用。填写时，不得出现课题申请人和课题组成员的姓名、单位名称等信息，统一用×××、××××××代表。否则，一律不得进入评审程序。]
  let notice=block(above:0pt,below:10pt,{set text(size:10.5pt,weight:"bold");set par(first-line-indent:(amount:21pt,all:true),leading:20.7pt,spacing:20.7pt);lead})
  let frame(x,h:auto,top-line:false)=block(width:W,height:h,breakable:h==auto,above:0pt,below:0pt,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:if top-line{.5pt}else{none}),inset:(x:5.5pt,top:16.5pt,bottom:6pt),x)
  if filled {
    frame({
      notice
      for (i,h,_,k) in items {
        if present(k) or (k=="body" and present("framework")) {
          heading([#i \[#text(h)\]],level:1,numbering:none,outlined:false)
          if k=="bibliography"{render-bib(s(k),size:12pt,leading:8pt)}
          else {set par(first-line-indent:(amount:24pt,all:true));s(k)}
          if k=="body" and present("framework") {
            heading([整体框架],level:2,numbering:none,outlined:false)
            set par(first-line-indent:(amount:24pt,all:true));s("framework")
          }
        }
      }
    })
  } else {
    let hb=measure(block(width:W,tab)).height
    frame({
      notice
      set par(first-line-indent:(amount:19pt,all:true),leading:8pt,spacing:8pt)
      for (i,h,d,_) in items { [#strong([#i \[#text(h)\]])　#d];parbreak() }
    },h:calc.max(270pt,552.4pt - hb))
    pagebreak();frame([],h:463pt,top-line:true)
  }
  v(9.4pt)
  block(width:W,above:0pt,below:0pt,breakable:false,inset:(left:44.4pt,right:22.2pt),{
    set text(font:zh-kai,size:10.5pt);set par(leading:20.7pt,spacing:20.7pt)
    [说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    parbreak()
    set par(first-line-indent:(amount:31.5pt,all:true))
    [2.课题名称要与《申请书》一致，一般不加副标题。#strong[申请人的前期成果不列入参考文献]。]
    parbreak()
    [3.#strong[研究基础]不得出现成果名称或项目名称、作者或负责人姓名、单位、刊物或出版社名称、#strong[发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为研究基础填写。]
    parbreak()
    [4.本表用 A4 版面排版，一般为 8 个页面。正文请用合适字号行距排版，各级标题可用黑体字，可加页。]
  })
}
