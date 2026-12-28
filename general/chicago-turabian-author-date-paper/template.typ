#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let base=(paper:"us-letter",margin:1in)
  let font=latin-serif
  let next()=pagebreak(weak:true)
  let ctr(c)=align(center,c)
  let title=if g("subtitle")==""{meta.title}else{[#meta.title:#linebreak()#g("subtitle")]}
  let t(c)=text(c,font:font,size:14pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:font,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:.5in,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
  if not blind{
    page(..base,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
      v(2.55in);ctr(t(title));v(1in)
      for v0 in (names.join(", "),g("course"),g("instructor"),g("institution"),g("due_date")).filter(s=>s!=""){
        ctr(v0);v(15.6pt)
      }
    })
  }
  set page(..base,header:context align(right,counter(page).display("1")),header-ascent:.48in,
    footer:none,numbering:none)
  show heading:hd=>{
    let n=hd.level
    let c=hd.body
    block(width:100%,sticky:true,above:27.6pt,below:15.6pt,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
      align(if n<=2{center}else{left},text(c,font:font,size:12pt,
        weight:if n in (1,3){"bold"}else{"regular"},
        style:if n in (2,4){"italic"}else{"normal"}))
    })
  }
  show quote.where(block:true):q=>block(above:12pt,below:12pt,{
    set text(size:12pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    pad(left:.5in,q.body)
  })
  show figure.caption:set text(font:font,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:font,size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show footnote.entry:set text(font:font,size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set footnote.entry(indent:.5in)
  if g("contents")==true{
    set page(..base,header:context align(right,counter(page).display("i")),header-ascent:.48in,footer:none,numbering:none)
    counter(page).update(if blind{1}else{2})
    ctr([Contents]);v(12pt);outline(title:none,depth:3,indent:1em);next()
  }
  let has-contents=g("contents")==true
  set page(..base,header:context {
    let n=if has-contents{here().page() - locate(<chi-main>).page() + 1}
      else{counter(page).get().first()}
    align(right,numbering("1",n))
  },header-ascent:.48in,footer:none,numbering:none)
  counter(page).update(if blind or has-contents{1}else{2})
  [#metadata(none)<chi-main>]
  if blind{ctr(t(title));v(12pt)}
  if "abstract" in slots{heading([Abstract],numbering:none);slots.abstract}
  slots.body
  if slots.bibliography not in (none,[]){
    next();ctr([References]);v(24pt)
    block({
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
      render-bib(slots.bibliography,size:12pt,leading:3pt,entry-spacing:12pt,hanging-indent:.5in)
    })
  }
  if "appendix" in slots{next();heading([Appendix],numbering:none);slots.appendix}
  if not blind and "acknowledgements" in slots{next();heading([Acknowledgments],numbering:none);slots.acknowledgements}
}
