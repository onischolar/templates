#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=442.55pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let p(k)=meta.at(k,default:"")
  let usable(v)=v not in ([],none,"")
  let s(k)=slots.at(k,default:[])
  let has(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}else{usable(s(k)) and measure(block(width:W - 11pt,s(k))).height>.1pt}
  let title=p("title")
  let cat=("major":"重大课题","key":"重点课题","general":"一般课题","young":"青年课题").at(if p("project_category")==none{""}else{p("project_category")},default:"")
  let fields=(
    ("1.","选题依据","本课题研究现状述评，选题的意义。","rationale"),
    ("2.","研究内容","本课题研究的基本思路、重点、难点和主要观点、研究大纲。","body"),
    ("3.","创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。","innovation"),
    ("4.","研究基础","已有相关成果，团队结构，主要参考文献。","research-basis"),
  )
  let filled=fields.any(f=>has(f.last())) or has("bibliography")
  set document(title:if usable(title){title}else{"山西省人力资源高质量发展重大专项研究课题论证活页"},author:())
  set page(paper:"a4",margin:(left:76.4pt,right:76.3pt,top:107.75pt,bottom:93.55pt),header:none,
    footer:context place(top+left,dx:.3pt,dy:-17.8pt,text(font:latin-serif,size:14pt)[— #h(3pt)#counter(page).display("1")#h(3pt) —]))
  set text(font:fang,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:fang,size:12pt)
  show heading:set block(sticky:true,above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  place(top+left,dx:.3pt,dy:5.6pt,text(font:hei,size:16pt)[附件3])
  let id(a,b,l,v)=table(columns:(a,b),inset:(x:0pt,top:0pt,bottom:7pt),stroke:.5pt,align:left+top,
    table.cell(align:left+horizon,block(width:100%,height:30.7pt,above:0pt,below:0pt,inset:(left:6.1pt),align(left+horizon,text(font:song,size:10.5pt,l)))),
    table.cell(align:left+top,inset:(left:6.6pt,right:4.2pt,top:1pt,bottom:7pt),{set text(font:song,size:10.5pt);set par(leading:4pt,spacing:4pt);v}))
  place(top+left,dx:2.8pt,dy:43.45pt,id(54pt,105.5pt,[项目序号],if usable(p("project_no")){p("project_no")}else{[]}))
  place(top+right,dx:-2.9pt,dy:43.45pt,id(65pt,96.1pt,[选题编号],
    if usable(p("topic_no")){p("topic_no")}else{text(fill:rgb("#c00000"))[（填写对应的选题方向编号）]}))
  place(top+left,dy:101.2pt,block(width:W,above:0pt,below:0pt,align(center,{
    set text(font:song,size:18pt,weight:"bold");set par(leading:9.2pt)
    [2026 年度山西省人力资源高质量发展重大专项#linebreak()研究课题论证活页]
  })))
  let line(l,v)=block(width:W,height:calc.max(33.8pt,measure(block(width:W - 82pt,text(font:kai,size:16pt,if usable(v){v}else{[]}))).height+9pt),above:0pt,below:0pt,
    {set text(font:kai,size:16pt);set par(leading:4pt,spacing:4pt);[#l#if usable(v){v}]})
  v(175.25pt)
  line([课题名称：],title)
  line([课题类别：],cat)
  v(-5.6pt)
  block(width:W,height:if filled{auto}else{331.7pt},above:0pt,below:0pt,breakable:filled,stroke:.5pt,inset:(x:5.4pt,top:3.4pt,bottom:7pt),{
    for (n,t,b,k) in fields {
      if has(k) or (k=="research-basis" and has("bibliography")){
        heading([#n\[#t\]],level:1,numbering:none,outlined:false)
        if has(k){s(k);parbreak()}
        if k=="research-basis" and has("bibliography"){
          heading([参考文献],level:2,numbering:none,outlined:false)
          render-bib(s("bibliography"),size:12pt,leading:8pt)
        }
      } else {
        set text(font:kai,weight:"bold")
        set par(leading:5.1pt,spacing:5.1pt)
        [#n\[#t\] #b];parbreak()
      }
    }
    if not filled{
      h(3pt)
      text(font:kai)[（字数以2500—3000字为宜，仿宋GB2312字体小四号，行距20磅）]
    }
  })
  v(2.8pt)
  block(width:W,above:0pt,below:0pt,breakable:false,{
    set text(font:kai,size:10.5pt)
    set par(leading:3.8pt,spacing:3.8pt)
    [说明：1.活页文字表述中不得直接或间接透露个人相关背景材料，否则取消参评资格。]
    parbreak()
    pad(left:31.4pt,{
      [2.课题申请人的前期相关成果只填写成果名称、成果形式和发表时间，不能填写作者姓名、单位、发表刊物等。];parbreak()
      [3.课题申请人的相关著作不列入参考文献。];parbreak()
      [4.课题类别为重大课题、重点课题、一般课题和青年课题。]
    })
  })
}
