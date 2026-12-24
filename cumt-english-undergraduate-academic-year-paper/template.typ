#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let yes(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let en=latin-serif+zh-serif
  let cn=zh-serif+latin-serif
  let gap=11.4pt
  let title=m("title")
  let title-en=if yes(m("title_en")){m("title_en")}else{title}
  let title-zh=if yes(m("title_zh")){m("title_zh")}else{title}
  let tx(x,z:12pt,b:false,f:en)=text([#x],font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b{"bold"}else{"regular"})
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let br()=pagebreak(weak:true)
  let front=<cumt-paper-front>
  let main=<cumt-paper-main>
  let mark=<cumt-paper-heading>
  set document(title:title-en,author:authors)
  set page(paper:"a4",margin:(left:31.75mm,right:31.75mm,top:25.4mm,bottom:25.4mm),header:none,footer:none)
  set text(font:en,size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:21pt,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #let field(k,y)=grid(columns:(auto,1fr),column-gutter:3pt,align:(left+top,left+top),
        tx(k,z:16pt,b:true,f:cn),block(inset:(bottom:3pt),stroke:(bottom:.5pt),flat(tx(y,z:16pt,f:cn))))
      #v(if authors.len()>1{80pt}else{137pt})
      #mid(tx([中国矿业大学外文学院],z:26pt,f:cn))
      #v(31pt)
      #mid(tx([#if yes(m("cohort")){[#m("cohort") ]}级学年论文],z:26pt,f:cn))
      #v(1fr)
      #pad(left:11pt,right:8pt)[
        #if authors.len()>1{
          field([姓　名：],authors.join("、"))
          v(9pt)
          field([学　号：],m("student_id"))
        }else{grid(columns:(1fr,1fr),column-gutter:11pt,field([姓　名：],authors.join("、")),field([学　号：],m("student_id")))}
        #v(23pt)
        #grid(columns:(1fr,1fr),column-gutter:11pt,field([专　业：],[英语]),field([班　级：],m("class_name")))
        #v(23pt)
        #tx([论文题目],z:16pt,b:true,f:cn)
        #v(10pt)
        #block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),mid(tx(title-en,z:16pt,b:true)))
        #v(25pt)
        #grid(columns:(1.25fr,1fr),column-gutter:11pt,field([指导教师：],m("advisor")),field([职　称：],m("advisor_rank")))
      ]
      #v(if authors.len()>1{22pt}else{50pt})
      #mid(tx([#m("completion_month")　　徐州],z:16pt,b:true,f:cn))
      #v(if authors.len()>1{20pt}else{39pt})
    ]
  }
  let pg(p)={
    let a=query(front).first().location().page()
    let b=query(main).first().location().page()
    if p < b {numbering("i",p - a + 1)}else{numbering("1",p - b + 1)}
  }
  set page(footer:context mid(tx(pg(here().page()),z:9pt)),footer-descent:24pt)
  [#metadata(none)<cumt-paper-front>]
  let front-title(a,f)=block(width:100%,above:15pt,below:69pt,sticky:true,mid(tx(a,z:16pt,b:true,f:f)))
  let zh-abs=s("abstract")
  let en-abs=s("abstract-en")
  if yes(zh-abs) and yes(en-abs){
    {
      set text(font:cn,lang:"zh")
      front-title(title-zh,cn)
      flat([#tx([摘要：],b:true,f:cn)#zh-abs])
      if yes(m("keywords")){v(34pt);flat([#tx([关键词：],b:true,f:cn)#m("keywords").replace(regex("[，,；;]+ *"),"，")])}
    }
    br()
  }
  if yes(en-abs) or yes(zh-abs){
    set text(lang:"en")
    front-title(title-en,en)
    flat([#tx([Abstract: ],b:true)#if yes(en-abs){en-abs}else{zh-abs}])
    let words=if yes(m("keywords_en")){m("keywords_en")}else if not yes(en-abs){m("keywords")}else{""}
    if yes(words){v(34pt);flat([#tx([Key Words: ],b:true)#words.replace(regex("[，,；;]+ *"),", ")])}
    br()
  }
  let hnum(..n)={let a=n.pos(); if a.len()==1{numbering("1.",..a)}else{numbering("1.1",..a)}}
  let nm(e)=if e.numbering!=none{[#numbering(hnum,..counter(heading).at(e.location()))#h(.6em)]}
  if yes(s("body")){
    front-title([Contents],en)
    {
      show outline.entry:r=>context{
        let e=r.element
        let ref=query(mark).find(x=>x.value==e.location())
        if ref!=none{block(width:100%,below:gap,flat(link(ref.location(),[#h((e.level - 1)*13pt)#nm(e)#e.body#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#pg(ref.location().page())])))}
      }
      outline(title:none,depth:3)
    }
    br()
  }
  [#metadata(none)<cumt-paper-main>]
  front-title(title-en,en)
  set heading(numbering:hnum)
  show heading:e=>context{
    [#metadata(e.location())<cumt-paper-heading>]
    block(width:100%,sticky:true,above:gap,below:gap,flat(tx([#nm(e)#e.body],b:true)))
  }
  show figure.caption:set par(first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  s("body")
  if yes(s("bibliography")){
    br()
    {
      show heading:e=>[#metadata(e.location())<cumt-paper-heading>#block(width:100%,below:18pt,sticky:true,flat(tx([Bibliography],z:14pt,b:true)))]
      heading([Bibliography],numbering:none)
    }
    render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap)
  }
}
