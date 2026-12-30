#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: [])
  let m(k) = meta.at(k, default: "")
  let has(v) = v not in (none, "", [], [ ], ())
  let named = not meta.is_blind
  let mode = m("document_mode")
  let authors = if named {meta.authors} else {()}
  let priv(k) = s(if named {k} else {k + "-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:18pt,below:12pt,sticky:true)
  show table: set par(leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  set figure.caption(separator:[: ])
  set table(inset:5pt)
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let sec(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let title()=if has(meta.title){block(sticky:true,strong(meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    pair([Short title],m("short_title"))
    if named {
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in all.enumerate(){[#super(str(i+1)) #u];parbreak()}
    }
    pair([Grant support],priv("funding"))
    pair([Abbreviations],s("abbreviations"))
    if named{
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      for a in contacts {pair([Correspondence],[#a.name; #a.at("email",default:"")])}
      pair([Address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      pair([Fax],m("correspondence_fax"))
      s("correspondence")
    }
    let conflict=priv("competing-interests")
    if has(conflict){pair([Disclosures],conflict)}
    else if m("conflict_status")=="none"{pair([Disclosures],[No conflicts of interest exist.])}
    pair([Preprint DOI],m("preprint_doi"))
    pair([Transcript profiling],m("transcript_accession"))
    pair([Word count],m("word_count"))
    if named{pair([Writing assistance],s("writing-assistance"))}
    pair([Data transparency],priv("data-availability"))
  }
  let abstract()={
    sec([Synopsis],s("synopsis"))
    let parts=(("abstract-background",[Background & Aims]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      s("abstract");parbreak()
      for (k,l) in parts{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let classify(h)=if h==none{none}else{
    let label=lower(h.body.at("text",default:""))
    if label in ("introduction","background"){"introduction"}
    else if label in ("methods","materials and methods","materials & methods","patients and methods","experimental procedures"){"methods"}
    else if label in ("results","results and discussion","results & discussion"){"results"}
    else if label in ("discussion","conclusions","conclusion"){"discussion"}
    else{none}
  }
  let sections()={
    let orders=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("methods",[Methods]))
    let body=s("body")
    let groups=()
    let g=(head:none,items:())
    for n in body.at("children",default:(body,)){
      if n.func()==heading and n.depth==1{
        if g.head!=none or g.items.len()>0{groups.push(g)}
        g=(head:n,items:())
      }else{g.items.push(n)}
    }
    if g.head!=none or g.items.len()>0{groups.push(g)}
    let represented=groups.map(g=>classify(g.head))
    let emitted=()
    let finish-methods()={
      sec([Ethical approval],priv("ethical-statement"))
      s("author-approval");parbreak()
      pair([Data transparency],priv("data-availability"))
    }
    for g in groups.filter(g=>classify(g.head)!="methods") {
      let key=classify(g.head)
      if key!=none{
        let at=orders.position(x=>x.first()==key)
        for (k,l) in orders.slice(0,at){
          if k not in represented and k not in emitted and has(s(k)){sec(l,s(k));emitted.push(k)}
        }
      }
      if g.head!=none{g.head}
      if key!=none and key not in emitted{s(key);emitted.push(key)}
      if key=="results" and lower(g.head.body.at("text",default:"")) in ("results and discussion","results & discussion") and "discussion" not in represented and "discussion" not in emitted {
        s("discussion");emitted.push("discussion")
      }
      g.items.join();parbreak()
    }
    for (k,l) in orders.slice(0,3){if k not in emitted and has(s(k)){sec(l,s(k));emitted.push(k)}}
    for g in groups.filter(g=>classify(g.head)=="methods"){
      g.head
      if "methods" not in emitted{finish-methods();s("methods");emitted.push("methods")}
      g.items.join();parbreak()
    }
    if "methods" not in emitted and (has(s("methods")) or has(priv("ethical-statement")) or has(s("author-approval")) or has(priv("data-availability"))){
      heading(numbering:none)[Methods];finish-methods();s("methods")
    }
  }
  let combined()={sections();s("tables");s("figures")}
  let capture(doc,only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{if not only{f};return}
      pdf.artifact([#metadata((number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<cmgh-art>])
      if not only{block(width:100%,align(center,[#p.number — artwork supplied separately.]))}
    }
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,table,figure.where(kind:table)):none
      show footnote: _=>[]
      pdf.artifact(doc)
    }else{doc}
  }
  let replay(legends:false)=context for (i,p) in query(<cmgh-art>).map(x=>x.value).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    if not legends{align(center,p.body)}
    block(width:100%,[#strong(p.number) #p.title])
    if p.translated!=none{block(p.translated)}
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  let supplement()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    sec([Supplementary material],s("supplementary"))
    sec([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){heading(numbering:none)[Appendix];counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  }
  let west()={set figure(numbering:none);sec([Supplementary Western Blots],s("western-blot"))}
  if mode=="cover-letter"{if named{sec([Cover letter],s("cover-letter"))}}
  else if mode=="western-blot"{title();west()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="graphical"{set figure(numbering:none);sec([Graphical abstract],s("graphical-abstract"))}
  else if mode=="figures"{capture(combined(),only:true);replay();sec([Additional figure legends],s("figure-legends"))}
  else{
    title-page()
    if has(s("body")) or has(s("abstract")) or has(s("synopsis")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    if mode=="revision"{capture(combined())}else{combined()}
    if named{sec([Acknowledgments],s("acknowledgements"));sec([Author contributions],s("author-contributions"))}
    sec([Declaration of generative AI and AI-assisted technologies in the writing process],priv("ai-disclosure"))
    refs()
    if mode=="revision"{context if query(<cmgh-art>).len()>0{heading(numbering:none)[Figure legends];replay(legends:true)}}
    sec([Additional figure legends],s("figure-legends"))
    if has(s("graphical-abstract")){
      if mode=="revision"{[Graphical abstract is supplied separately.];parbreak()}
      else{{set figure(numbering:none);sec([Graphical abstract],s("graphical-abstract"))}}
    }
    if mode=="complete"{
      supplement()
      {west()}
      if named{sec([Cover letter],s("cover-letter"))}
    }else{
      if ("supplementary","supplementary-caption","appendix").any(k=>has(s(k))){[Supplementary material is submitted separately.];parbreak()}
      if has(s("western-blot")){[Supplementary Western Blots are supplied separately.];parbreak()}
    }
  }
}
