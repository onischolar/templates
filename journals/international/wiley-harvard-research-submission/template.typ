#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let summary_on_title=g("title_summary",d:"no")=="yes"
  let mind=g("manuscript_profile",d:"standard")=="mind-language"
  let maps=g("manuscript_profile",d:"standard")=="maps"
  let revised=mind or g("submission_stage",d:"initial")=="revision"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=if maps{1.8pt}else{15.6pt}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4),heading.where(level:5)):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.]) if maps
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    for a in authors{
      block([*#a.name*#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("correspondence_phone")){block([*Telephone:* #g("correspondence_phone")])}
    section("contact-details",[Correspondence])
  }
  let private()=if named{
    if has(s("acknowledgements")) or has(s("funding")) or has(s("ai-declaration")) or mode=="title"{
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      if has(s("funding")) or mode=="title"{heading(level:2,numbering:none)[Funding statement];s("funding");parbreak()}
      if mind{if has(s("ai-declaration")){block([*AI use declaration:* #s("ai-declaration")])}}else{section("ai-declaration",[AI use declaration])}
    }
    section("author-contributions",[Author contributions (CRediT)])
    if has(s("conflicts")) or g("conflict_status")=="none" or mode=="title"{
      heading(numbering:none)[Conflicts of interest]
      if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
      parbreak()
    }
    section("ethics",[Ethics approval statement])
    if not maps and (has(s("data-availability")) or mode=="title"){heading(numbering:none)[Data availability statement];s("data-availability");parbreak()}
    section("permission",[Permission to reproduce material])
    if mode in ("title","complete"){
      section("consent",[Patient consent statement])
      section("trial-registration",[Clinical trial registration])
    }else if has(s("consent")) or has(s("trial-registration")){block(width:100%,[Patient consent and clinical trial statements belong on the separate title page.])}
  }
  let maps-data()=if maps{heading(numbering:none)[Data availability statement];s(if named{"data-availability"}else{"data-availability-blind"});parbreak()}
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:lead,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let classification()=if has(g("jel_codes")){block(width:100%,below:lead,[*JEL classification:* #g("jel_codes")])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let main-content()={s("body");s("figures");s("tables")}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect(content,source-only:false)={
    show figure:f=>context{
      if f.kind!=image{if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let descriptions=if mind and source-only{graphic-alt(if p==none{f.body}else{p.body}).filter(has).dedup()}else{()}
      let actual-alt=if mind and source-only{if descriptions.len()>0{descriptions.join("; ")}else if p!=none and p.title!=none{number-text(p.title)}else if f.caption!=none{number-text(f.caption.body)}else{none}}else{f.at("alt",default:none)}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:actual-alt))<ijcs-art>])
      if not source-only{
        if maps{align(center,if p==none{f.body}else{p.body})}
        else{block(width:100%,above:6pt,below:6pt,align(center,[Figure#if n!=none{[ #n]} supplied separately.]))}
      }
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijcs-source-note>])}
      if mind or maps{set heading(bookmarked:false);show image:none;show pagebreak:none;pdf.artifact(content)}else{pdf.artifact(content)}
    }else{content}
  }
  let art(images:false)=context{
    let items=query(<ijcs-art>).map(m=>m.value)
    if not images and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if images{
        if i>0{pagebreak(weak:true)}
        if maps{align(center,x.body)}else{figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      }else if x.caption!=none{block(width:100%,below:lead,[#strong[#if maps{[Fig.]}else{[Figure]}#if x.n!=none{[ #x.n]}.] #x.caption])}
      if not maps or not images{
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
    if not maps or not images{section("figure-legends",[Additional figure legends])}
  }
  if mode=="title"{
    title();ident();maps-data()
    if summary_on_title{abstract();classification()}
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    private()
  }
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode=="figures" or mode=="legends"{
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<ijcs-source-note>).any(m=>m.value==f.note.location()){f}
    if mode=="figures"{title(t:[Figures])}
    collect({main-content();if maps{appendix()}},source-only:true)
    art(images:mode=="figures")
  }
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");appendix();refs()}
  else{
    title()
    ident()
    abstract()
    maps-data()
    if mind and has(g("word_count")){block([*Word count:* #g("word_count")])}
    classification()
    if maps{collect({main-content();appendix()})}else{
      if revised and mode!="complete"{collect(main-content())}else{main-content()}
      if not revised or mode=="complete"{appendix()}
      else if has(s("appendix")){block(width:100%,above:6pt,[Appendices are submitted as supporting information.])}
    }
    if named{private()}else{
      section("conflicts-blind",[Conflicts of interest])
      section("ethics-blind",[Ethics approval statement])
      if not maps{section("data-availability-blind",[Data availability statement])}
      if mind{if has(s("ai-declaration-blind")){heading(numbering:none)[Notes];s("ai-declaration-blind")}}else{section("ai-declaration-blind",[AI use declaration])}
    }
    refs()
    if maps or (revised and mode!="complete"){art()}else{section("figure-legends",[Additional figure legends])}
    if mode=="complete"{section("supplement",[Supporting information])}
    else if has(s("supplement")){block(width:100%,above:6pt,[Supporting information is submitted separately.])}
  }
}
