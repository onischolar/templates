#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let W=504pt
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let kai=latin-serif.slice(0,2)+zh-kai
  let title=meta.at("title",default:"")
  let get(k)=slots.at(k,default:[])
  let has(k)=if k=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}else{get(k) not in ([],none) and measure(block(width:W - 10.8pt,get(k))).height>.1pt}
  let rows=(
    ("1. ","现状分析","本项目研究中的政策现状、工作进展及存在的主要问题分析；","current-situation"),
    ("2. ","研究内容","主要内容和研究框架；","body"),
    ("3. ","创新之处","项目研究的亮点及初步政策建议。","innovation"),
    ("4．","研究基础","项目申请人前期相关研究成果、核心观点等。","research-basis"),
    ("5．","参考文献","开展本项目研究的主要中外参考文献。","bibliography"),
  )
  let filled=rows.any(r=>has(r.last()))
  set document(title:if title in (none,""){"福建省社科规划应用研究项目论证活页"}else{title},author:())
  set page(paper:"a4",margin:(left:45.7pt,right:45.6pt,top:56.7pt,bottom:56.7pt),header:none,footer:none)
  set text(font:song,size:12pt,lang:"zh",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  let prose(c)={
    set par(first-line-indent: (amount: 2em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  set table(align:left+top)
  show heading:set text(font:hei,size:12pt)
  show heading:set block(sticky:true,above:12.0pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>{show figure.caption:cap=>block(sticky:true,breakable:false,cap);it}
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  let id(a,b,t)=table(columns:(a,b),inset:0pt,stroke:.75pt,align:left+horizon,
    block(width:100%,height:32.2pt,above:0pt,below:0pt,inset:(left:9.3pt),align(left+horizon,text(font:song,size:10.5pt,t))),[])
  place(top+left,dx:28.8pt,dy:.5pt,id(70.8pt,81pt,[项目批准号]))
  place(top+right,dx:-28.8pt,dy:.5pt,id(63pt,87.6pt,[项目编号]))
  place(top+left,dy:76.9pt,block(width:W,above:0pt,below:0pt,align(center,{
    set text(font:song,size:18pt,weight:"bold")
    set par(leading:28.8pt)
    [福建省社科规划应用研究项目论证活页#linebreak()（参考式样）]
  })))
  v(158.3pt)
  let name={set text(font:hei,size:15pt);set par(leading:5pt,spacing:5pt);[项目名称：#if title!=none{title}]}
  let name-h=calc.max(31.7pt,measure(block(width:W - 10.8pt,name)).height+10pt)
  block(width:W,height:name-h,above:0pt,below:0pt,stroke:.5pt,inset:(x:5.4pt),align(left+horizon,name))
  block(width:W,height:if filled{auto}else{374.1pt},breakable:filled,above:0pt,below:0pt,
    stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(left:5.4pt,right:5.4pt,top:8.5pt,bottom:7pt),{
      {
        set text(size:10.5pt,weight:"bold")
        set par(leading:20.7pt,spacing:20.7pt)
        h(21pt)
        [本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。总字数不超过3000字。]
      }
      parbreak()
      v(4.7pt)
      for (n,t,b,k) in rows {
        if has(k){
          heading([#n\[#t\]],level:1,numbering:none,outlined:false)
          if k=="bibliography"{render-bib(get(k),size:12pt,leading:8pt)}else{prose(get(k));parbreak()}
        } else {
          pad(left:21.6pt,[#strong([#n\[#t\]])  #b]);parbreak()
        }
      }
    })
  let notes=(
    (-3.9pt,[填写说明：]),
    (25.3pt,strong[一、活页填写有下列情形的，一律不得进入通讯评审：]),
    (26.1pt,[1.活页直接或间接透露个人信息或相关背景资料的；]),
    (30.5pt,[2.活页项目名称与《申请书》不一致的；]),
    (30.5pt,[3.前期相关研究成果#strong[填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等的；]),
    (43.3pt,[（注：前期相关研究成果只填成果名称、成果形式、作者排序、是否核心期刊等。）]),
    (31.3pt,[4.前期成果填写已结项或在研项目的项目批准号的；]),
    (25.3pt,[#strong[二、]本表限用#strong[一张]A3纸双面印制中缝装订，正文请用合适字号行距排版，各级标题可用黑体字。]),
  )
  let guide(i)={
    let (x,t)=notes.at(i)
    block(width:W,above:0pt,below:0pt,breakable:false,inset:(left:x,right:2pt),{
      set text(font:kai,size:12pt)
      set par(leading:19.2pt,spacing:19.2pt)
      t
    })
  }
  v(7pt)
  if not filled{
    for i in range(5){guide(i);if i < 4{v(19.2pt)}}
    pagebreak()
    v(7pt)
    for i in range(5,8){guide(i);if i < 7{v(19.2pt)}}
  }else{
    for i in range(8){guide(i);if i < 7{v(10pt)}}
  }
}
