#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let french=m("manuscript_language",default:"en")=="fr"
  let loc(en,fr)=if french{fr}else{en}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if french{"fr"}else{"en"},region:"CA",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<jpids-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jpids-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      let quals=m("author_qualifications").split(";")
      authors.enumerate().map(((i,a))=>[
        #a.name#if has(quals.at(i,default:"")){[, #quals.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field(loc([Corresponding author:],[Auteur correspondant :]),a.name);field(loc([Email:],[Courriel :]),a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field(loc([Present address (#a.name):],[Adresse actuelle (#a.name) :]),a.present_address)}}
      field(loc([Address:],[Adresse :]),m("correspondence_address"));field(loc([Telephone:],[Téléphone :]),m("correspondence_phone"))
    }
  }
  let details()={
    title();signatures()
    if named{field(loc([Source of funding:],[Source de financement :]),s("funding"));heading(numbering:none,loc([Potential conflicts of interest],[Conflits d’intérêts potentiels]));s("conflict-of-interest");parbreak()}
    else{field(loc([Potential conflicts of interest:],[Conflits d’intérêts potentiels :]),s("conflict-of-interest-blind"))}
  }
  let abstract()={
    set text(lang:"en",region:"CA")
    let parts=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{if has(s(k)){field(l,s(k))}}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if named{
      part("author-contributions",loc([Author contributions],[Contributions des auteurs]))
      part("acknowledgements",loc([Acknowledgments],[Remerciements]))
      part("funding",loc([Study funding],[Financement de l’étude]))
    }
    heading(numbering:none,loc([Data availability statement],[Déclaration de disponibilité des données]));safe("data-availability");parbreak()
    declaration("ai-disclosure",loc([AI disclosure],[Déclaration sur l’IA]))
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods","méthodes","matériel et méthodes","méthodologie"))
    if methods!=none{
      nodes.slice(0,methods+1).join()
      if has(safe("ethics")){field(loc([Ethical approval:],[Approbation éthique :]),safe("ethics"))}
      if has(safe("consent")){field(loc([Consent:],[Consentement :]),safe("consent"))}
      if has(s("statistical-analyses")){field(loc([Statistical analyses:],[Analyses statistiques :]),s("statistical-analyses"))};if has(safe("trial-registration")){field(loc([Trial registration:],[Enregistrement de l’essai :]),safe("trial-registration"))}
      nodes.slice(methods+1).join()
    }else{
      nodes.join()
      if has(safe("ethics")){field(loc([Ethical approval:],[Approbation éthique :]),safe("ethics"))}
      if has(safe("consent")){field(loc([Consent:],[Consentement :]),safe("consent"))}
      if has(s("statistical-analyses")){field(loc([Statistical analyses:],[Analyses statistiques :]),s("statistical-analyses"))};if has(safe("trial-registration")){field(loc([Trial registration:],[Enregistrement de l’essai :]),safe("trial-registration"))}
    }
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    field(loc([Date:],[Date :]),m("cover_date"))
    title()
    if has(s("cover-letter")){s("cover-letter");parbreak()}
    part("preprint-disclosure",loc([Related or similar works],[Travaux connexes ou similaires]))
    signatures()
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,loc([References],[Références]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jpids-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{loc([appears after References.],[figure après les références.])}else{loc([is supplied separately.],[est fourni séparément.])}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jpids-art> #if not only{loc([Unnumbered table appears after References.],[Le tableau non numéroté figure après les références.])}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jpids-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jpids-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0{pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jpids-note").update(0)
      {
        show footnote:f=>{counter("jpids-note").step();context{let n=counter("jpids-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jpids-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jpids-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        block(width:100%,[*Alt text:* #if values.len()>0{values.join("; ")}else{loc([Not supplied.],[Non fourni.])}])
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,loc([Supplementary Material],[Documents supplémentaires]))
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,loc([Figure legends],[Légendes des figures]));replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="graphical-abstract"{show figure:f=>f.body;s("graphical-abstract")}
  else if mode=="cover"{cover-letter()}
  else{
    details()
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    part("appendix",loc([Appendix],[Annexe]))
    context if query(<jpids-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<jpids-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,loc([Figure Legends],[Légendes des figures]));replay(image,graphics:mode=="complete");s("figure-legends")}
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,loc([Graphical abstract],[Résumé graphique]));show figure.where(kind:image):set figure(numbering:none,outlined:false);s("graphical-abstract")}
      if named and ("preprint-disclosure","cover-letter").any(k=>has(s(k))){pagebreak(weak:true);cover-letter()}
    }else{
      
      if has(s("supplementary")){loc([Supplementary material is supplied separately.],[Les documents supplémentaires sont fournis séparément.]);parbreak()}
      if has(s("graphical-abstract")){loc([Graphical abstract is supplied separately.],[Le résumé graphique est fourni séparément.]);parbreak()}
    }
  }
}
