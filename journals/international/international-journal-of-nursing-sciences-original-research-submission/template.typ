#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=s(if named {k} else {k+"-blind"})
  let mode=g("document_mode",d:"main")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt+3pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular")
  set figure(numbering:"1",gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none {()} else if c.func()==footnote {(c.body,)} else {c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<ijnss-note-source>).any(m=>m.value==e.note.location()){e}
  show:oni-figures.with(layout:p=>if p.kind==table{
    let notes=notes-of(p.body)
    p.words
    p.captions
    {
      counter("ijnss-note").update(0)
      show footnote:f=>{
        counter("ijnss-note").step()
        context{[#super(numbering("a",counter("ijnss-note").get().first()))#metadata(f.location())<ijnss-note-source>]}
      }
      p.body
    }
    if p.note!=none{block(above:5pt,p.note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
    p.footnotes
  }else{oni-figure-layout(p)})
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let coi()={
    if has(priv("competing-interests")){field([Declaration of competing interests],priv("competing-interests"))}
    else if named and g("conflict_status")=="none"{field([Declaration of competing interests],[The authors declare no competing interests.])}
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",hyphenate:false,meta.title))}
  let title-page()={
    title()
    if named {
      for a in authors {
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote(numbering:"1",[Present address: #a.present_address])}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors {
        if a.at("corresponding",default:false){pair([Corresponding author],a.name)}
        if has(a.at("email",default:"")){pair([Email],a.email)}
      }
      pair([Correspondence address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      if mode=="title-page"{
        field([Acknowledgements],s("acknowledgements"))
        coi()
      }
    }
  }
  let abs-keys=((("abstract-objective","abstract-background"),[Objectives]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions","abstract-conclusion"),[Conclusions]))
  let abstract()={
    if has(s("abstract")) or abs-keys.any(x=>x.first().any(k=>has(s(k)))) {
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-keys{pair(l,keys.map(s).filter(has).join([ ]))}
    }
    pair([Trial registration],g("trial_registration"))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.sorted(key:lower).join("; "))}
  }
  let chinese-abstract()={
    set text(lang:"zh",font:zh-serif)
    if has(g("title_zh")){block(width:100%,below:8pt,text(size:14pt,weight:"bold",g("title_zh")))}
    field([摘要],s("abstract-zh"))
    pair([关键词],g("keywords_zh"))
  }
  let zh-present=has(s("abstract-zh")) or has(g("title_zh")) or has(g("keywords_zh"))
  let methods-extra()={
    field([Ethical approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let body-content()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let defs=(([Introduction],"introduction",([Introduction],[INTRODUCTION])),([Materials and methods],"methods",([Methods],[Materials and Methods],[Materials and methods],[METHODS])),([Results],"results",([Results],[RESULTS])),([Discussion],"discussion",([Discussion],[DISCUSSION])),([Conclusions],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])))
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let content-of(i)={s(defs.at(i).at(1));if i==1{methods-extra()};parbreak()}
    for i in range(2){if indices.at(i)==none and has(s(defs.at(i).at(1))){heading(defs.at(i).first());content-of(i)}}
    for (i,el) in parts.enumerate(){el;if i in indices{content-of(indices.position(v=>v==i))}}
    if indices.at(1)==none and not has(s("methods")){methods-extra()}
    for i in range(2,defs.len()){if indices.at(i)==none and has(s(defs.at(i).at(1))){heading(defs.at(i).first());content-of(i)}}
    s("tables")
    s("figures")
    field([Figure legends],s("figure-legends"))
  }
  let statements()={
    if named{field([Author contributions],s("author-contributions"));field([CRediT],s("credit"))}
    if has(priv("funding")){field([Funding],priv("funding"))}
    else if named and g("funding_status")=="none"{field([Funding],[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])}
    coi()
    field([Data availability],priv("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the writing process],priv("ai-disclosure"))
    if named{field([Acknowledgements],s("acknowledgements"))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let appendices()=context{
    let doc=s("appendix")
    if not has(doc){return}
    let saved=(counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let parts=doc.at("children",default:(doc,))
    let arm=0
    if not parts.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    for el in parts{
      if el.func()==heading and el.depth==1{
        arm+=1
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        el
      }else{
        let n=calc.max(arm,1)
        set figure(numbering:i=>numbering("A.1",n,i))
        set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
        el
      }
    }
    for (c,n) in saved{c.update(n)}
  }
  let has-supp=("supplementary","supplementary-references").any(k=>has(s(k)))
  let supp()={field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  if mode=="title-page"{title-page()}
  else if mode=="chinese-abstract"{chinese-abstract()}
  else if mode=="supplement"{title();supp();refs()}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page()
    abstract()
    body-content()
    statements()
    refs()
    appendices()
    if zh-present{
      if mode=="complete"{pagebreak(weak:true);chinese-abstract()}
      else {[Chinese abstract is supplied separately.];parbreak()}
    }
    if has-supp{
      if mode=="complete"{supp()}
      else {[Supplementary material is supplied separately.];parbreak()}
    }
    if named and has(s("cover-letter")){
      if mode=="complete"{field([Cover letter],s("cover-letter"))}
      else {[Cover letter is supplied separately.];parbreak()}
    }
  }
}
