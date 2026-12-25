#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let g(k,d:"")={let value=meta.at(k,default:none);if value==none{d}else{value}}
  let blind=meta.is_blind
  let order=g("title_order",d:"en-ja")
  let ja=order!="en-ja"
  let local(x)=if ja{oni-passage("ja",x)}else{x}
  let js=latin-serif.slice(0,5)
  let frame=(paper:"a4",margin:25.4mm,numbering:none,header:none)
  let raw-names=if blind {()}else{meta.authors.map(a=>a.name).filter(x=>x!=none and x!="")}
  let japanese-name=if blind{""}else{g("kanji_name")}
  let roman-name=if blind{""}else if g("roman_name")!=""{g("roman_name")}else if japanese-name=="" and raw-names.len()>0{raw-names.join(", ")}else{""}
  let author=(japanese-name,roman-name).filter(x=>x!=none and x!="")
  let a=g("abridged",d:false)
  let cn(x,lang:"en",sz:12pt,w:"regular")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
    if lang=="ja" {oni-passage("ja",text(size:sz,weight:w,x))}
    else {text(font:latin-serif,lang:lang,size:sz,weight:w,x)}
  }))
  set document(title:meta.title,author:author)
  set text(font:if ja{js}else{latin-serif},lang:if ja{"ja"}else{"en"},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:if ja{1em}else{0.5in},all:true),leading:8pt,spacing:8pt)
  if g("spine",d:false) and not blind {
    page(..frame,footer:none,{
      let t=meta.title
      if ja {align(center,stack(dir:ttb,spacing:0pt,..t.clusters().map(x=>oni-passage("ja",x))))}
      else{align(center+horizon,rotate(-90deg,t))}
      if author.len()>0 {v(1fr);cn(author.join("　"),lang:if japanese-name!=""{"ja"}else{"en"})}
    })
    return
  }
  page(..frame,footer:none,{
    v(42mm)
    cn(if a{[博士論文（要約）]}else{[博士論文]},lang:"ja")
    cn(if a{[Doctoral Thesis (Abridged)]}else{[Doctoral Thesis]})
    v(23mm)
    cn(meta.title,lang:if ja{"ja"}else{"en"})
    let alt=g("title_translation")
    if order!="ja" and alt!="" {
      cn(if ja{[(#alt)]}else{[（#alt）]},lang:if ja{"en"}else{"ja"})
    }
    if author.len()>0 {
      v(24mm)
      if japanese-name!=""{cn(japanese-name,lang:"ja")}
      if roman-name!=""{cn(roman-name)}
    }
  })
  let start(l)=query(<graspp-main>).any(x=>x.location().page()<=l.page())
  let folio(l)=numbering(if start(l){"1"}else{"i"},counter(page).at(l).first())
  set page(..frame,footer:context cn(folio(here())))
  counter(page).update(1)
  let section(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set heading(numbering:"1.1")
  show heading: hd=>context{
    let prefix=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    block(width:100%,above:if hd.level==1{16pt}else{12pt},below:if hd.level==1{12pt}else{8pt},sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
      if hd.level==1 {cn([#prefix#hd.body],sz:12pt,w:"bold",lang:if ja{"ja"}else{"en"})}
      else{local(text(weight:"bold")[#prefix#hd.body])}
    })
  }
  if "abstract" in slots{
    section(if ja{[概要]}else{[Abstract]});local(slots.abstract);pagebreak(weak:true)
  }
  if "abstract-en" in slots{
    section([Abstract]);slots.at("abstract-en");pagebreak(weak:true)
  }
  if not blind and "acknowledgements" in slots{
    section(if ja{[謝辞]}else{[Acknowledgements]});local(slots.acknowledgements);pagebreak(weak:true)
  }
  section(if ja{[目次]}else{[Table of Contents]},listed:false)
  context for hd in query(heading).filter(x=>x.outlined and x.level<=3){
    let pre=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    block(link(hd.location(),pad(left:(hd.level - 1)*1em,{
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      [#pre#local(hd.body)#box(width:1fr,repeat[.])#folio(hd.location())]
    })))
  }
  pagebreak(weak:true)
  counter(page).update(1)
  [#metadata(none)<graspp-main>]
  counter(heading).update(0)
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading(if ja{[序論]}else{[Introduction]})};local(slots.introduction)}
  {show heading.where(level:1):hd=>{if hd.numbering!=none{pagebreak(weak:true)};hd};local(slots.body)}
  if "conclusion" in slots { pagebreak(weak:true);
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(if ja{[結論]}else{[Conclusion]}) }; local(section-content)
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if slots.bibliography not in (none,[]){
    pagebreak(weak:true);section(if ja{[参考文献]}else{[References]})
    local(render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt,hanging-indent:0.5in))
  }
  if "appendix" in slots{
    let d=slots.appendix
    let run=if d.func()==[].func(){d.children}else{(d,)}
    let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
    let k=run.position(root)
    if k!=none and k>0{
      let pre=run.slice(0,k)
      let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
      run=anchor+(run.at(k),)+pre+run.slice(k+1)
    }
    let app(n,t,source:none)={
      pagebreak(weak:true)
      let name=if ja{[付録]}else{[Appendix]}
      keep-label(source,section(if t==[]{[#name #numbering("A",n)]}else{[#name #numbering("A",n): #t]}))
    }
    let i=0
    if not run.any(root){i+=1;app(i,[])}
    for x in run {if root(x){i+=1;app(i,x.body,source:x)}else{local(x)}}
  }
}
