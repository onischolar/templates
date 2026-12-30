#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let complete=mode=="complete"
  let narrative=g("article_type",d:"original")=="narrative"
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("main","complete")
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none {()} else if c.func()==footnote {(c.body,)} else {c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<ajcd-note-source>).any(m=>m.value==e.note.location()) and not query(<ajcd-art-source-note>).any(m=>m.value==e.note.location()){e}
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("ajcd-note").update(0)
      show footnote:f=>{
        counter("ajcd-note").step()
        context{[#super(numbering("a",counter("ajcd-note").get().first()))#metadata(f.location())<ajcd-note-source>]}
      }
      body
    }
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #n])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{p.words;table-with-notes(p.body,p.note,p.captions);p.footnotes}else{oni-figure-layout(p)})
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,text(size:16pt,weight:"bold",meta.title))}
  let title-page()={
    title()
    if named{
      for (i,a) in authors.enumerate(){
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(x=>x.at("corresponding",default:false)){pair([Corresponding author],[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}]);pair([ORCID],a.at("orcid",default:""))}
    }
    pair([Running heading],g("short_title"))
  }
  let abs-labs=((( "abstract-background",),[Background]),(("abstract-objective",),[Objective]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusions]))
  let abstract()={
    if has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in abs-labs{
        let v=keys.map(s).filter(has).join([ ])
        if narrative{if has(v){v;parbreak()}}else{pair(l,v)}
      }
    }
    pair([Registration],g("registration_id"))
    field([Plain Language Summary],s("plain-language-summary"))
    heading(numbering:none,if g("key_points_heading")=="decision-makers"{[Key Points for Decision Makers]}else{[Key Points]})
    if has(s("key-points")){s("key-points");parbreak()}
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-content()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let defs=(([Introduction],"introduction",([Introduction],[INTRODUCTION])),([Methods],"methods",([Methods],[METHODS],[Materials and Methods],[Materials and methods])),([Results],"results",([Results],[RESULTS])),([Discussion],"discussion",([Discussion],[DISCUSSION])),([Conclusions],"conclusions",([Conclusion],[Conclusions],[CONCLUSION])))
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    let exists(i)=has(s(defs.at(i).at(1))) or (i==1 and (has(g("registration_id")) or has(priv("ai-disclosure"))))
    let content-of(i)={s(defs.at(i).at(1));if i==1{pair([Registration],g("registration_id"));field([AI assistance],priv("ai-disclosure"),level:2)};parbreak()}
    for i in range(2){if indices.at(i)==none and exists(i){heading(defs.at(i).first());content-of(i)}}
    for (i,el) in parts.enumerate(){el;if i in indices{content-of(indices.position(v=>v==i))}}
    for i in range(2,defs.len()){if indices.at(i)==none and exists(i){heading(defs.at(i).first());content-of(i)}}
    s("tables")
    s("figures")
    field([Additional figure legends],s("figure-legends"))
  }
  let declaration(l,v)={heading(numbering:none,level:2,l);if has(v){v};parbreak()}
  let declarations()={
    if named{field([Acknowledgments],s("acknowledgements"))}
    heading(numbering:none)[Declarations]
    declaration([Funding],priv("funding"))
    declaration([Conflicts of Interest],priv("competing-interests"))
    declaration([Availability of data and material],priv("data-availability"))
    declaration([Ethics approval],priv("ethics"))
    declaration([Consent to participate],priv("consent-participate"))
    declaration([Consent for publication],priv("consent-publication"))
    declaration([Code availability],priv("code-availability"))
    declaration([Author contributions],if named{s("author-contributions")}else{[Withheld for anonymous review.]})
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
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
  let supp()={appendices();field([Supplementary information],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  if mode=="supplement"{title();supp();refs()}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page()
    abstract()
    counter(heading).update(0)
    body-content()
    declarations()
    refs()
    if complete{supp();if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){block(above:8pt)[Supplementary information is supplied separately.]}
      if named and has(s("cover-letter")){block(above:8pt)[Cover letter is supplied separately.]}
    }
  }
}
