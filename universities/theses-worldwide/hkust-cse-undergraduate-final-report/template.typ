#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],[ ],"",none)
  let blind=m("is_blind")==true
  let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let date=m("submission_date")
  let code=m("project_code")
  let course=m("course_code")
  let year=m("academic_year")
  let adviser=m("advisor")
  let kind=m("project_type",d:"FYP")
  let sans=latin-sans
  let ser=latin-serif
  let tx(x,z:12pt,f:ser,b:false)=text([#x],font:f,size:z,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let br()=pagebreak(weak:true)
  let short(x,z:16pt,below:24pt,f:ser)=block(width:100%,sticky:true,above:0pt,below:below,mid(tx(x,z:z,b:true,f:f)))
  let base=15pt
  let bstart=<hkust-cse-start>
  let ctag=<hkust-cse-heading>
  let ap=<hkust-cse-appendix>
  let last=<hkust-cse-last-main>
  let numbered(..ns)={
    let a=ns.pos()
    if a.len()==1{numbering("1.",a.first())}else{a.map(str).join(".")}
  }
  let num(e)=if e.numbering!=none{[#numbering(numbered,..counter(heading).at(e.location()))#h(9pt)]}
  set document(title:title,author:authors)
  set page(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer:none)
  set text(lang:"en",font:ser,size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:base,spacing:base,first-line-indent:0pt,justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind and has(code){page(align(center+horizon,tx(code,z:60pt,f:sans,b:true)))}
  page[
    #let pt(x,b:false)=tx(x,f:sans,b:b)
    #set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
    #v(12pt)
    #short([#kind Final Report],below:29pt,f:sans)
    #short(title,z:22pt,below:42pt,f:sans)
    #if not blind and authors.len()>0{mid(pt([by]));v(13pt);mid(pt(authors.join(", ")))}
    #if not blind and has(code){v(12pt);mid(pt(code,b:true))}
    #if not blind and has(adviser){v(38pt);mid(pt([Advised by]));v(15pt);mid(pt(adviser))}
    #v(1fr)
    #if has(course){mid(pt([Submitted in partial fulfillment of the requirements for #course]));v(10pt);mid(pt([in the]))}
    #v(10pt)
    #mid(pt([Department of Computer Science and Engineering]))
    #v(12pt)
    #mid(pt([The Hong Kong University of Science and Technology]))
    #if has(year){v(12pt);mid(pt(year))}
    #if not blind and has(date){v(34pt);mid(pt([Date of submission: #date]))}
    #v(26pt)
  ]
  if not blind and has(s("acknowledgements")){short([Acknowledgements]);s("acknowledgements");br()}
  if has(s("abstract")){
    short([Abstract]);s("abstract")
    br()
  }
  let pg(l)=l.page() - query(bstart).first().location().page() + 1
  if m("toc",d:true)!=false and has(s("body")){
    short([Table of Contents],below:32pt)
    {
      let row(c,l,indent:0pt)=block(width:100%,above:0pt,below:6pt,plain(link(l,[
        #h(indent)#tx(c,f:sans)
        #box(width:1fr,repeat([.],gap:1pt))#h(6pt)#tx(str(pg(l)),f:sans)
      ])))
      show outline.entry:r=>context{
        let e=r.element
        let a=query(ctag).find(x=>x.value==e.location())
        if a!=none{row([#num(e)#e.body],a.location(),indent:(e.level - 1)*24pt)}
      }
      outline(title:none,depth:2)
      context{for x in query(ap){row(x.value,x.location())}}
    }
    br()
  }
  set page(footer:context place(bottom,dy:-19mm,block(width:100%,mid(tx(str(pg(here())),z:10pt,f:sans)))),
    footer-descent:0pt)
  [#metadata(none)<hkust-cse-start>]
  set heading(numbering:numbered)
  show heading:e=>context{
    [#metadata(e.location())<hkust-cse-heading>]
    let z=if e.level==1{18pt}else if e.level==2{14pt}else{12pt}
    block(width:100%,sticky:true,above:if e.level==1{24pt}else{18pt},below:if e.level==1{16pt}else{11pt},
      plain(tx([#num(e)#e.body],z:z,b:true)))
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,mid(tx(c,z:11pt)))
  show table:set par(leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:right)
  {
    set par(spacing:base + 22.8pt)
    s("body")
  }
  if has(s("bibliography")){
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)
  }
  [#metadata(none)<hkust-cse-last-main>]
  let apps=counter("hkust-cse-app")
  let top-e=<hkust-cse-app-top>
  let a-head(x)=context{
    let a=numbering("A",apps.get().first())
    let ns=counter(heading).at(query(last).first().location())
    let idx=ns.first()+apps.get().first()
    let l=[#idx. Appendix #a#if has(x){[: #x]}]
    [#metadata(l)<hkust-cse-appendix>]
    block(width:100%,sticky:true,above:0pt,below:20pt,plain(tx(l,z:16pt,b:true)))
  }
  if has(s("appendix")){
    br()
    {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      context{if query(top-e).len()==0{apps.step();a-head([])}}
      show heading:e=>{
        if e.level==1{
          br();[#metadata(none)<hkust-cse-app-top>];apps.step();a-head(e.body)
        }else{
          block(width:100%,sticky:true,above:14pt,below:10pt,plain(tx(e.body,z:12pt,b:true)))
        }
      }
      let raw=s("appendix")
      let original=raw.at("children",default:(raw,))
      let k=original.position(x=>x.func()==heading and x.at("depth",default:1)==1)
      let items=if k==none{original}else{
        let prefix=original.slice(0,k);let anchor=prefix.last(default:none)
        let anchored=anchor!=none and anchor.func()==(context {}).func()
        (if anchored{(anchor,)}else{()})+(original.at(k),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(k+1)
      }
      items.join()
    }
  }
}
