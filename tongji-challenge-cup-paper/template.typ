#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let face=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  let txt(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt);c})
  let ctr(c,n:16pt,f:zh-sans)=align(center,text(c,font:f,size:n,weight:"bold"))
  let mark(k)=if g("category")==k{[☑]}else{[□]}
  let next()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let has-head=nodes(slots.body).any(c=>c.func()==heading)
  let head=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),txt(grid(columns:(32mm,1fr),
    column-gutter:3mm,align:left+horizon,if blind{[]}else{image("header.png",width:30mm)},
    align(center,text(meta.title,font:zh-sans,size:9pt)))))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:3pt,spacing:3pt)
  if not blind{
    page(..base,header:head,header-ascent:9mm,footer:none,numbering:none,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      v(13mm);align(center,image("university.png",width:111mm));v(14mm)
      ctr([TONGJI UNIVERSITY],n:16pt,f:latin-serif);v(23mm)
      ctr([2027 年“挑战杯”科技作品竞赛],n:20pt);v(7mm)
      ctr([同济大学校内选拔赛],n:20pt);v(1fr)
      let label(c)=text(c,font:zh-sans,size:14pt,weight:"bold")
      let team=if g("team")==""{names.join("、")}else{[ #g("team")　#names.join("、") ]}
      grid(columns:(35mm,1fr),row-gutter:10pt,
        label([论文题目：]),meta.title,label([学院全称：]),g("college"),
        label([专业全称：]),g("major"),label([申报团队：]),team,
        label([指导教师：]),g("advisor"),label([申报类别：]),[#mark("个人项目") 个人项目　#mark("集体项目") 集体项目])
      v(18mm)
    })
  }
  set page(..base,header:head,header-ascent:9mm,footer:none,numbering:none)
  if "abstract" in slots{
    ctr(meta.title);v(10.5pt);ctr([摘要],n:14pt);v(10.5pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(10.5pt);txt([#text([关键词：],font:zh-sans,size:12pt,weight:"bold")#meta.keywords_list.join("，")])}
  }
  if "abstract-en" in slots{
    next()
    let en=if g("title_en")!=""{g("title_en")}else{meta.at("title-en",default:"")}
    if en!=""{ctr(upper(en),f:latin-serif);v(10.5pt)}
    ctr([ABSTRACT],n:14pt,f:latin-serif);v(10.5pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(10.5pt);txt([#text([Key words:],size:12pt,weight:"bold") #meta.keywords_en_list.join(", ")])}
  }
  if has-head{
    next();ctr([目录]);v(10.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    outline(title:none,depth:3,indent:2em)
  }
  next()
  set page(..base,header:head,header-ascent:9mm,
    footer:context{
      let n=here().page() - locate(<paper-start>).page() + 1
      let total=locate(<paper-end>).page() - locate(<paper-start>).page() + 1
      align(center,text([第#n#[]页共#total#[]页],font:face,size:9pt))
    },footer-descent:11mm,numbering:none)
  [#metadata(none)<paper-start>]
  counter(page).update(1)
  let hh(..a)={
    let v=a.pos()
    if v.len()<=3{numbering("1.1",..v)}else if v.len()==4{numbering("A.",v.last())}else{numbering("a.",v.last())}
  }
  set heading(numbering:hh)
  show heading:hd=>{
    let d=hd.level
    let n=(16pt,12pt,10.5pt).at(d - 1,default:10.5pt)
    let c=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.5em)#hd.body]}
    block(width:100%,sticky:true,above:10.5pt,below:if d==1{10.5pt}else{5pt},{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      pad(left:if d>=4{21pt}else{0pt},align(if d==1{center}else{left},text(c,font:zh-sans,size:n,weight:"bold")))
    })
  }
  let seq(i)=context numbering("1-1",counter(heading).get().at(0,default:0),i)
  show figure.where(kind:image):set figure(supplement:[图],numbering:seq)
  show figure.where(kind:table):set figure(supplement:[表],numbering:seq)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show math.equation.where(block:true):set math.equation(numbering:i=>context numbering("(1-1)",counter(heading).get().at(0,default:0),i))
  for x in nodes(slots.body){
    if x.func()==heading and x.depth==1{
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation.where(block:true)).update(0)
    }
    x
  }
  if slots.bibliography not in (none,[]){next();heading([参考文献],numbering:none);render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:3pt)}
  if "appendix" in slots{next();heading([附录],numbering:none);slots.appendix}
  if not blind and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
  [#metadata(none)<paper-end>]
}
