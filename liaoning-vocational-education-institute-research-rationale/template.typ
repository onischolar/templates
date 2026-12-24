#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=504pt
  let title=meta.at("title",default:"")
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let s(k)=slots.at(k,default:[])
  let has-bib=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let present(k)=if k=="bibliography"{has-bib}else{s(k) not in ([],none) and measure(block(width:W - 11pt,s(k))).height>0.1pt}
  let rows=(
    ("1","选题说明","选题所研究的具体问题、研究视角和核心概念（略写）。","topic-statement"),
    ("2","选题依据","国内外相关研究的学术史梳理及研究动态（略写）。","rationale"),
    ("3","研究内容","本课题的研究对象、总体框架、重点难点、主要目标、研究计划及其可行性等。","body"),
    ("4","创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。","innovation"),
    ("5","预期成果","成果形式、使用去向及预期社会效益等。（略写）","outcomes"),
    ("6","研究基础","申请人前期调研、研究情况，核心观点等。（略写）","research-basis"),
    ("7","参考文献","开展本课题研究的主要中外参考文献。（略写）","bibliography"),
  )
  let filled=rows.any(k=>present(k.last())) or present("framework")
  let raw=meta.at("planned_outputs",default:"")
  let data=(if raw==none{""}else{raw}).split("\n").filter(x=>x!="").map(x=>x.replace("｜","|").split("|"))
  set document(title:if title in ("",none){"辽宁省职业教育研究院科研课题论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.6pt,top:57pt,bottom:59.7pt),header:none,footer-descent:21pt,
    footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show heading:set text(font:song,size:12pt,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let fixed(t,h,a:center+horizon)=block(width:100%,height:h,above:0pt,below:0pt,align(a,t))
  let labels=([序号],[成果名称],[成果形式],[成果等级],[完成时间])
  let name=text(font:hei,size:15pt,[课题名称：#if title!=none{title}])
  let name-height=calc.max(31.7pt,measure(block(width:W - 11pt,name)).height+10.5pt)
  let top-table=table(align:left+top,stroke:.5pt,inset:0pt,columns:(46.5pt,198.5pt,69.4pt,72.3pt,117.3pt),
    table.cell(colspan:5,inset:(left:5.5pt,right:5.5pt),fixed(name,name-height,a:left+horizon)),
    table.header(repeat:true,
      table.cell(colspan:5,fixed(text(font:hei,size:15pt,[预期研究成果]),31.7pt)),
      ..labels.map(x=>fixed(text(font:song,size:10.5pt,weight:"bold",x),31.7pt))),
    ..range(calc.max(5,data.len())).map(i=>{
      let r=data.at(i,default:())
      (fixed(if i < data.len(){str(i+1)}else{[]},28.86pt),
        ..range(4).map(j=>table.cell(align:if j==0 or measure(text(r.at(j,default:""))).width > (198.5pt,69.4pt,72.3pt,117.3pt).at(j) - 8pt {left+top}else{center+horizon},
          inset:(x:4pt,y:4pt),r.at(j,default:""))))
    }).flatten())
  let lead=[本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰，总字数不超过 7000 字。]
  let note=block(width:W,above:0pt,below:0pt,breakable:false,{
    set text(font:zh-kai,size:12pt,weight:"bold");set par(leading:19.2pt,spacing:19.2pt)
    [说明：1.活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
    parbreak();pad(left:49.3pt,[2.课题名称要与《申报书》一致，一般不加副标题。])
  })
  let frame(c,h:auto,top-rule:false)=block(width:W,height:h,above:0pt,below:0pt,breakable:h==auto,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:if top-rule{.5pt}else{none}),inset:(x:5.5pt,top:9pt,bottom:5pt),c)
  v(10pt);block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-serif,size:18pt,weight:"bold")[辽宁省职业教育研究院 2027 年度科研课题论证活页]));v(18.8pt)
  block(above:0pt,below:0pt,breakable:true,top-table)
  if filled {
    frame({
      block(above:0pt,below:12pt,text(size:10.5pt,weight:"bold",lead))
      for (i,h,_,k) in rows {
        if present(k) or (k=="body" and present("framework")) {
          heading([#i#text(".")#h：],level:1,numbering:none,outlined:false)
          if k=="bibliography"{render-bib(s(k),size:12pt,leading:8pt)}
          else{set par(first-line-indent:(amount:24pt,all:true));s(k)}
          if k=="body" and present("framework") {
            heading([框架思路],level:2,numbering:none,outlined:false)
            set par(first-line-indent:(amount:24pt,all:true));s("framework")
          }
        }
      }
    })
  } else {
    let anchor=46.8pt + measure(block(width:W,top-table)).height
    frame({
      set par(first-line-indent:(amount:21pt,all:true),leading:8pt,spacing:8pt)
      block(above:0pt,below:12pt,text(size:10.5pt,weight:"bold",lead))
      for (i,h,d,_) in rows {
        if i=="2"{v(7.8pt)}
        [#strong([#i#text(".")#h：])#d]
        if i=="3"{linebreak();[（框架思路要列出研究提纲或目录）]}
        parbreak()
      }
    },h:calc.max(249pt,724pt - anchor))
    pagebreak();frame([],h:391.7pt,top-rule:true)
  }
  v(8.5pt);note
}
