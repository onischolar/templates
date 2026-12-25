#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let g(k,d:"")={let v=meta.at(k,default:none);if v==none{d}else{v}}
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let font=latin-serif.slice(0,5)
  let core=(paper:"a4",margin:30mm,header:none,numbering:none)
  let folio(ctx)=str(counter(page).at(ctx).first())
  let block-title(t,s:12pt,w:"regular",before:0pt,after:0pt)=block(width:100%,above:before,below:after,sticky:true,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
    text(t,font:font,size:s,weight:w,lang:"ja")
  }))
  set document(title:meta.title,author:names)
  set text(font:font,size:12pt,lang:"ja",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8mm,spacing:8mm,first-line-indent:(amount:1em,all:true))
  page(..core,footer:none,{
    v(39mm)
    block-title(meta.title)
    if not blind and names.len()>0{
      v(22mm)
      block-title(if p("division")==""{names.join("、")}else{[#names.join("、")（#p("division")）]})
    }
    if p("submission_year")!=""{v(15mm);block-title(p("submission_year"))}
  })
  set page(..core,footer:if g("folios",d:false){context block-title(folio(here()),s:10pt)}else{none})
  counter(page).update(1)
  let cjk=regex("[\p{Han}\p{Hiragana}\p{Katakana}\u{3000}-\u{303f}]+")
  show cjk: set text(tracking:-.5mm)
  set heading(numbering:"1.1")
  show heading: hd=>context{
    let no=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    block(width:100%,sticky:true,above:if hd.level==1{10pt}else{6pt},below:8pt,{
      set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
      text(weight:"bold")[#no#hd.body]
    })
  }
  let named(x)=heading(x,numbering:none)
  if g("toc",d:false){
    block-title([目次],w:"bold",after:10pt)
    context for hd in query(heading).filter(x=>x.outlined and x.level<=3){
      let no=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
      block(link(hd.location(),pad(left:(hd.level - 1)*1em,{
        set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
        [#no#hd.body#box(width:1fr,repeat[.])#folio(hd.location())]
      })))
    }
    pagebreak(weak:true)
  }
  if "abstract" in slots {named([概要]);slots.abstract}
  if "abstract-en" in slots {named([Abstract]);slots.at("abstract-en")}
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[緒言]};slots.introduction}
  slots.body
  if "conclusion" in slots { 
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[結論] }; section-content
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true);named([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:8mm,entry-spacing:8mm,hanging-indent:1.5em)
  }
  if "appendix" in slots{
    pagebreak(weak:true);named([付録]);slots.appendix
  }
  if not blind and "acknowledgements" in slots{
    named([謝辞]);slots.acknowledgements
  }
}
