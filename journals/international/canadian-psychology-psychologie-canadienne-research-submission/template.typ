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
  let mode=m("document_mode",default:"complete")
  let lead=15.6pt
  let fr=m("manuscript_language")=="fr"
  let L(en,frtext)=if fr{frtext}else{en}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if fr{"fr"}else{"en"},region:"CA",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show table:set par.line(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<cap-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<cap-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){if orgs.len()>1{[#authors.filter(a=>u in units(a)).map(a=>a.name).join([, ])];parbreak()};[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field(L([Corresponding author:],[Auteur correspondant :]),a.name);field(L([Email:],[Courriel :]),a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field(L([Present address (#a.name):],[Adresse actuelle (#a.name) :]),a.present_address)}}
      field(L([Address:],[Adresse :]),m("correspondence_address"));field(L([Telephone:],[Téléphone :]),m("correspondence_phone"))
    }
  }
  let value(k,status,empty)=if has(safe(k)){safe(k)}else if m(status) in ("none","not-applicable"){empty}else{[Not supplied.]}
  let decls()={
    part("author-note",L([Author Note],[Note des auteurs]));part("acknowledgements",L([Acknowledgments],[Remerciements]))
    part("author-contributions",L([Author contributions],[Contributions des auteurs]))
    part("funding",L([Funding],[Financement]));part("conflict-of-interest",L([Conflict of interest],[Conflits d’intérêts]))
    part("ethics",L([Ethics approval],[Approbation éthique]));part("consent",L([Informed consent],[Consentement éclairé]))
    part("consent-publication",L([Consent for publication],[Consentement à la publication]));part("data-availability",L([Data availability],[Disponibilité des données]))
    field(L([AI disclosure:],[Déclaration relative à l’IA :]),s("ai-disclosure"));field(L([Writing assistance:],[Aide à la rédaction :]),s("writing-assistance"))
  }
  let details()={title();if named{signatures();decls()}}
  let abstract()={part("abstract",L([Abstract],[Résumé]));field(L([Clinical trial registration:],[Enregistrement de l’essai :]),safe("clinical-registration"));if meta.keywords_list.len()>0{field(L([Keywords:],[Mots-clés :]),meta.keywords_list.join("; "))};part("public-significance",L([Public Significance Statement],[Déclaration d’importance publique]))}
   let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={field(L([Consent for publication:],[Consentement à la publication :]),safe("consent-publication"));if not named{field(L([AI disclosure:],[Déclaration relative à l’IA :]),safe("ai-disclosure"));field(L([Writing assistance:],[Aide à la rédaction :]),safe("writing-assistance"));field(L([Data availability:],[Disponibilité des données :]),safe("data-availability"))}}
  let clean-body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Method],[Materials and Methods],[Materials and methods],[Méthode],[Méthodes],[Matériel et méthodes]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Discussion],[Results and Discussion],[Résultats],[Résultats et discussion]))}else{let next=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if next!=none{next.at(0)}}
    let eth()=if has(safe("ethics")) or has(safe("consent")){
      if method==none{heading(numbering:none,L([Methods],[Méthode]))}
      field(L([Ethics approval:],[Approbation éthique :]),safe("ethics"));field(L([Informed consent:],[Consentement éclairé :]),safe("consent"))
    }
    for (i,e) in nodes.enumerate(){if i==after{eth()};e}
    if after==none{eth()}
    s("tables");s("figures")
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,L([References],[Références]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<cap-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<cap-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cap-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<cap-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("cap-note").update(0)
      {
        show footnote:f=>{counter("cap-note").step();context{let n=counter("cap-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<cap-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<cap-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
        let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
        if values.len()>0{block(width:100%,[*Alt text:* #values.join("; ")])}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    title();signatures(details:false);heading(numbering:none,L([Supplemental Content],[Contenu supplémentaire]))
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,L([Figure legends],[Légendes des figures]));replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover-letter"{if named{title();signatures();part("cover-letter",L([Cover letter],[Lettre d’accompagnement]));decls()}}
  else if mode=="reporting-checklist"{title();statement("reporting-checklist",L([Reporting checklist],[Liste de vérification]))}

  else{
    if named{details()}else{title()}
    pagebreak(weak:true);abstract()
    pagebreak(weak:true)
    clean-body();part("figure-legends",L([Additional figure legends],[Légendes supplémentaires]))
    declarations()
    part("appendix",L([Appendix],[Annexe]))
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if mode=="complete"{
      if named{part("cover-letter",L([Cover letter],[Lettre d’accompagnement]))};if has(safe("reporting-checklist")){pagebreak(weak:true);statement("reporting-checklist",L([Reporting checklist],[Liste de vérification]))};if has(s("supplementary")){pagebreak(weak:true);supp()}
    }else{
      
      if has(s("supplementary")){L([Supplementary material is supplied separately.],[Le matériel supplémentaire est fourni séparément.]);parbreak()};if has(safe("reporting-checklist")){L([Reporting checklist is supplied separately.],[La liste de vérification est fournie séparément.]);parbreak()}
    }
  }
}
