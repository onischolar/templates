#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let padded=authors.map(a=>if a.match(regex("^[一-鿿]{2}$"))!=none{a.clusters().join("　")}else{a})
  let cn=zh-serif+latin-serif
  let kai=zh-kai+latin-serif
  let title=m("title")
  let tx(x,z:12pt,f:cn,b:false)=text([#x],font:f,size:z,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let br()=pagebreak(weak:true)
  let baseline=11.4pt
  let folio(c)=place(bottom,dy:-13mm,block(width:100%,mid(tx(c,z:10.5pt,f:latin-serif))))
  set document(title:title,author:authors)
  set page(paper:"a4",margin:(left:35mm,right:25mm,top:25mm,bottom:25mm),header:none,footer:none)
  set text(font:cn,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:baseline,spacing:baseline,first-line-indent:(amount:24pt,all:true),justify:false)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      #align(right,flat(tx([学号：#m("student_id") \
        学院：#m("college")],z:16pt)))
      #v(64pt)
      #mid(tx([西安翻译学院],z:60pt,f:kai))
      #v(22pt)
      #mid(tx([本科毕业论文（设计）],z:32pt,f:kai))
      #v(1fr)
      #let row(k,x)=grid(columns:(84pt,1fr),column-gutter:5pt,align:(right+top,center+top),
        tx(k,z:16pt),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.55pt),mid(tx(x,z:16pt))))
      #pad(left:42pt,right:42pt)[
        #row([论文题目：],[#title#if has(m("subtitle")){linebreak();m("subtitle")}])
        #v(15pt)#row([学生姓名：],authors.join("、"))
        #v(15pt)#row([指导教师：],m("advisor"))
        #v(15pt)#row([学科专业：],m("major"))
      ]
      #v(54pt)
      #mid(tx([提交时间：#m("submission_date")],z:16pt,b:true))
      #v(69pt)
    ]
  }
  let front=<xafu-front>
  let main=<xafu-main>
  let s-folio(p)={
    let a=query(front).first().location().page()
    let b=query(main).first().location().page()
    if p < b{numbering("I",p - a + 1)}else{str(p - b + 1)}
  }
  set page(footer:context folio(s-folio(here().page())),footer-descent:0pt)
  [#metadata(none)<xafu-front>]
  let mark=<xafu-outlined>
  let hnum(..a)=numbering("1.1",..a.pos())
  let print-num(e)=if e.numbering!=none{[#numbering(hnum,..counter(heading).at(e.location()))#h(.7em)]}
  let sect(x,z:15pt,above:0pt,below:23.4pt)=block(width:100%,above:above,below:below,sticky:true,mid(tx(x,z:z,b:true)))
  let head(x,z:15pt,above:0pt,below:23.4pt)={
    show heading:e=>[#metadata(e.location())<xafu-outlined>#sect(x,z:z,above:above,below:below)]
    heading(x,numbering:none)
  }
  if has(s("abstract")) or has(s("abstract-en")){
    v(15.6pt)
    sect(title,below:if has(m("subtitle")){7pt}else{13pt})
    if has(m("subtitle")){block(width:100%,sticky:true,below:13pt,mid(tx(m("subtitle"))))}
    if padded.len() > 0{block(width:100%,sticky:true,below:23.4pt,mid(tx(padded.join("、"))))}
    if has(s("abstract")){[#tx([摘要：])#s("abstract")]}
    if has(m("keywords")){parbreak();[#tx([关键词：])#m("keywords").replace(regex("[，,；;]+ *"),"；")]}
    if has(s("abstract-en")){
      v(23.4pt)
      if has(m("title_en")){block(width:100%,sticky:true,below:17pt,mid(tx(m("title_en"),z:15pt,f:latin-serif)))}
      set text(font:latin-serif,lang:"en")
      [#tx([Abstract: ],f:latin-serif,b:true)#s("abstract-en")]
      if has(m("keywords_en")){parbreak();[#tx([Key Word: ],f:latin-serif,b:true)#m("keywords_en").replace(regex("[，,；;]+ *"),"; ")]}
    }
    br()
  }
  context if m("toc",d:true)!=false and query(heading).any(h=>h.outlined and h.level<=3){
    sect([目　录])
    {
      show outline.entry:r=>context{
        let e=r.element
        let x=query(mark).find(a=>a.value==e.location())
        if x!=none{
          block(width:100%,above:0pt,below:baseline,flat(link(x.location(),[
            #h((e.level - 1)*16pt)#print-num(e)#e.body
            #box(width:1fr,repeat([.],gap:1pt))#h(4pt)#s-folio(x.location().page())
          ])))
        }
      }
      outline(title:none,depth:3)
    }
    br()
  }
  if has(s("symbols")){head([主要符号表]);s("symbols");br()}
  [#metadata(none)<xafu-main>]
  set heading(numbering:hnum)
  show heading:e=>context{
    let l=e.level
    let x=[#print-num(e)#e.body]
    if l==1{br()}
    [#metadata(e.location())<xafu-outlined>]
    if l==1{sect(x)}
    else{block(width:100%,sticky:true,above:if l==2{23.4pt}else{baseline},below:if l==2{23.4pt}else{baseline},flat(tx(x,z:if l==2{14pt}else{12pt},b:true)))}
  }
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote.entry:set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set figure(numbering:"1")
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set math.equation(numbering:"（1）")
  s("body")
  if has(s("bibliography")){head([参考文献],above:23.4pt);render-bib(s("bibliography"),size:12pt,leading:baseline,entry-spacing:baseline)}
  if has(s("appendix")){br();head([附录]);{
    set heading(numbering:none)
    show heading:e=>[#metadata(e.location())<xafu-outlined>#block(width:100%,sticky:true,above:12pt,below:8pt,flat(tx(e.body,z:14pt,b:true)))]
    s("appendix")
  }}
  if not blind and has(s("acknowledgements")){br();head([致　　谢],z:14pt,above:23.4pt);s("acknowledgements")}
}
