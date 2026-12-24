#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let cn=zh-serif+latin-serif
  let sans=zh-sans+latin-serif
  let tx(x,z:12pt,f:cn,b:false)=text(x,size:z,font:f,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let br()=pagebreak(weak:true)
  let bas=(23.4pt - 12pt)
  set document(title:title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm),header:none,footer:none)
  set text(font:cn,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:bas,spacing:bas,justify:false,first-line-indent:(amount:24pt,all:true))
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      #v(106pt)
      #mid(tx([包头师范学院],z:26pt,f:sans,b:true))
      #v(15pt)
      #mid(text(tracking:.09em,tx([本科毕业论文],z:36pt,f:sans,b:true)))
      #v(1fr)
      #let rule(x)=block(width:100%,inset:(bottom:1pt),stroke:(bottom:.45pt),tx([#x],z:14pt,b:true))
      #let row(k,x)=grid(columns:(83pt,1fr),column-gutter:8pt,align:(left+top,left+top),tx(k,z:14pt,b:true),rule(x))
      #pad(left:49pt,right:76pt)[
        #row([题　　　目：],block(width:100%,above:0pt,below:0pt)[#underline(offset:3pt,stroke:.4pt)[#title]#v(1pt)#box(width:100%,height:18pt)])
        #v(5.5pt)#row([学生姓名：],names.join("、"))
        #v(5.5pt)#row([学　　　号：],m("student_id"))
        #v(5.5pt)#row([学　　　院：],[文学院])
        #v(5.5pt)#row([专　　　业：],m("major"))
        #v(5.5pt)#row([班　　　级：],m("class_name"))
        #v(5.5pt)#row([指导教师：],[#m("advisor")#if has(m("advisor")) and has(m("advisor_rank")){[ #m("advisor_rank")]}])
      ]
      #v(46.5pt)
      #mid(tx(if has(m("completion_month")){m("completion_month")}else{[二〇　　年　　月]},b:true))
      #v(84pt)
    ]
  }
  if has(title) or has(m("title_en")){
    page[
      #v(115.5pt)
      #set par(leading:13.2pt,spacing:13.2pt,first-line-indent:0pt)
      #if has(title){mid(tx(title,z:18pt,f:sans))}
      #if has(m("title_en")){mid(tx(m("title_en"),z:18pt,f:latin-serif,b:true))}
    ]
  }
  let hnum(..a)={
    let n=a.pos()
    let l=n.len()
    let k=n.last()
    if l==1{numbering("第一章",k)}
    else if l==2{numbering("第一节",k)}
    else if l==3{numbering("一.",k)}
    else if l==4{numbering("（一）",k)}
    else if l==5{numbering("1.",k)}
    else{numbering("（1）",k)}
  }
  let dest=<bttc-outline>
  let unnumbered(t)=t in ([绪论],[绪　论],[结论],[结　论],[结语])
  let num(e)=if e.numbering!=none and not unnumbered(e.body){
    let n=counter(heading).at(e.location())
    if e.level==1{
      let skipped=query(selector(<bttc-unnumbered>).before(e.location())).len()
      n=(calc.max(1,n.first()-skipped),)
    }
    [#numbering(hnum,..n)#h(.7em)]
  }
  let labeled(x,z:16pt,f:sans,above:0pt,below:30pt)={
    show heading:e=>[#metadata(e.location())<bttc-outline>#block(sticky:true,width:100%,above:above,below:below,mid(tx(x,z:z,f:f)))]
    heading(x,numbering:none,level:1)
  }
  if has(s("abstract")){
    v(82pt)
    labeled([摘　要],z:15pt,below:20pt)
    set par(leading:8pt,spacing:8pt,justify:false)
    s("abstract")
    if has(m("keywords")){parbreak();[#tx([关键词：],z:14pt,f:sans)#m("keywords").replace(regex("[,，;；]+ *"),"；")]}
    br()
  }
  if has(s("abstract-en")){
    v(82pt)
    labeled([Abstract],z:15pt,f:latin-serif,below:19pt)
    set text(font:latin-serif,size:14pt,lang:"en",top-edge:14pt,bottom-edge:0pt)
    set par(leading:4.2pt,spacing:4.2pt,first-line-indent:(amount:28pt,all:true),justify:false)
    s("abstract-en")
    if has(m("keywords_en")){parbreak();[Key words: #m("keywords_en").replace(regex("[,，;；]+ *"),"; ")]}
    br()
  }
  let main=<bttc-main>
  let folio(p)=p - query(main).first().location().page() + 1
  context if m("toc",d:true)!=false and query(heading).any(h=>h.outlined and h.level<=4){
    v(24pt)
    block(sticky:true,width:100%,below:28pt,mid(tx([目　录],z:16pt,f:sans)))
    {
      show outline.entry:r=>context{
        let e=r.element
        let a=query(dest).find(x=>x.value==e.location())
        if a!=none{
          let l=e.level
          let p=folio(a.location().page())
          let z=if l==1{14pt}else{12pt}
          let f=if l==1{sans}else{cn}
          block(width:100%,above:0pt,below:if l==1{19pt}else{8pt},flat(link(a.location(),[
            #h((l - 1)*14pt)#tx([#num(e)#e.body],z:z,f:f)
            #if p>0{[#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#p]}
          ])))
        }
      }
      outline(title:none,depth:4)
    }
    br()
  }
  set page(footer:context{
    let p=folio(here().page())
    if p>0{place(bottom,dy:-14mm,block(width:100%,mid(tx(str(p),z:10.5pt,f:latin-serif))))}
  },footer-descent:0pt)
  [#metadata(none)<bttc-main>]
  set heading(numbering:hnum)
  show heading:e=>context{
    let l=e.level
    let t=e.body
    let special=unnumbered(t)
    let z=if l==1{16pt}else if l==2{15pt}else if l==3{14pt}else{12pt}
    let x=if t==[绪论]{[绪　论]}else if t==[结论]{[结　论]}else if special{t}else{[#num(e)#t]}
    if l==1{br()}
    [#metadata(e.location())<bttc-outline>]
    if l==1 and special{[#metadata(none)<bttc-unnumbered>]}
    block(sticky:true,width:100%,above:if l==1{0pt}else{z*1.3},below:if l<=2{z*1.6}else{z*1.3},
      if l<=2{mid(tx(x,z:z,f:sans))}else{flat(tx(x,z:z,f:sans))})
  }
  show quote.where(block:true):set text(font:zh-kai+latin-serif)
  show quote.where(block:true):set par(first-line-indent:(amount:24pt,all:true),leading:bas,spacing:bas)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(indent:0pt,gap:4pt)
  set figure(numbering:"1")
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  show table:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  set math.equation(numbering:(n)=>[公式 #n],number-align:right+horizon)
  s("body")
  if has(s("bibliography")){br();labeled([参考文献]);render-bib(s("bibliography"),size:12pt,leading:bas,entry-spacing:bas)}
  if has(s("appendix")){
    br();labeled([附　录]);{
      set heading(numbering:none)
      show heading:e=>[#metadata(e.location())<bttc-outline>#block(sticky:true,width:100%,above:12pt,below:8pt,flat(tx(e.body,z:if e.level==1{15pt}else{14pt},f:sans)))]
      s("appendix")
    }
  }
  if not blind and has(s("acknowledgements")){br();labeled([致　谢]);s("acknowledgements")}
}
