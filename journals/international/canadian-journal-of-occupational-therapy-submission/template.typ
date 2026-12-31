#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let french=meta.lang_code=="fr"
  let L(en,fr)=if french{fr}else{en}
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"CA",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading.where(level:3):it=>strong([#it.body. ])
  show heading.where(level:4):it=>strong(emph([#it.body. ]))
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(stroke:(x:none,y:1pt),inset:(x:4pt,y:4pt))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:L([Table],[Tableau]))
  show figure.caption:set align(left)
  set figure(gap:6pt)
  show footnote.entry:e=>context if not query(<asj-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<asj-source-note>).any(x=>x.value==e.note.location()){e}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let signatures()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,v) in ((L("Email","Courriel"),a.at("email",default:"")),(L("ORCID","ORCID"),a.at("orcid",default:"")),(L("Present address","Adresse actuelle"),a.at("present_address",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){field(L([Corresponding author:],[Auteur correspondant :]),a.name);field(L([Telephone:],[Téléphone :]),a.at("phone",default:""));field(L([Address:],[Adresse :]),a.at("address",default:""))}
    }
    field(L([Corresponding author contact:],[Coordonnées de correspondance :]),m("correspondence_address"))
    part("author-credentials",L([Degrees and professional designations],[Diplômes et titres professionnels]))
  }
  let details()={title();signatures()}
  let abstract()={
    let parts=(("abstract-background",L([Background],[Description])),("abstract-purpose",L([Purpose],[But])),("abstract-methods",L([Method],[Méthodologie])),("abstract-results",L([Findings],[Résultats])),("abstract-conclusions",L([Conclusion],[Conclusion])))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){heading(numbering:none,L([Abstract],[Résumé]))
      {set par(first-line-indent:0pt);if has(s("abstract")){s("abstract");parbreak()};parts.filter(p=>has(s(p.first()))).map(p=>[#strong[#p.last().] #s(p.first())]).join([ ]);parbreak()}
    }
    if meta.keywords_list.len()>0{field(L([Key words:],[Mots clés :]),meta.keywords_list.join(", "))}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("method","methods","methodology","méthodologie","méthode"))
    let info={declaration("ethics",L([Ethical approval],[Approbation déontologique]));declaration("consent",L([Consent],[Consentement]));declaration("trial-registration",L([Trial registration],[Inscription de l’essai]))}
    if methods!=none{oni-run-in-headings(nodes.slice(0,methods+1).join()+info+nodes.slice(methods+1).join(),levels:(3,4))}else{oni-run-in-headings(nodes.join(),levels:(3,4));info}
    s("tables");s("figures")
  }
  let disclosure()=if named{
    part("acknowledgements",L([Acknowledgments],[Remerciements]))
    part("author-contributions",L([Author contributions],[Contributions des auteurs]))
    part("funding",L([Funding disclosure],[Divulgation du financement]))
    if has(s("conflict-of-interest")) or m("conflict_status")=="none"{heading(numbering:none,L([Conflicts of Interest],[Conflits d’intérêts]));if has(s("conflict-of-interest")){s("conflict-of-interest")}else{L([The Author(s) declare(s) that there is no conflict of interest.],[Le ou les auteurs/autrices déclarent qu’il n’y a pas de conflit d’intérêts.])}}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,L([References],[Références]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let cover()=if named{field(L([Date:],[Date :]),m("cover_date"));block(L([Editor-in-Chief, Canadian Journal of Occupational Therapy],[Rédaction en chef, Revue canadienne d’ergothérapie]));title();s("cover-letter");parbreak();signatures()}
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<asj-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete"{L([appears after References.],[figure à la suite des références.])}else{L([is supplied separately.],if f.kind==image{[est fournie séparément.]}else{[est fourni séparément.]})}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<asj-art> #if not only{[#if mode=="complete"{L([Unnumbered table appears after References.],[Tableau non numéroté après les références.])}else{L([An unnumbered table is supplied separately.],[Un tableau non numéroté est fourni séparément.])}]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<asj-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<asj-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[#strong[#p.supplement #p.n]\ #emph(p.title)]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("asj-note").update(0)
      {
        show footnote:f=>{counter("asj-note").step();context{let n=counter("asj-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<asj-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<asj-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(numbering("a",item.value.mark)) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }

  let supp()={
    heading(numbering:none,L([Supplementary Material],[Documents supplémentaires]))
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(supplement:L([Appendix],[Annexe]),numbering:"A.1")
      show heading.where(level:1):it=>block(above:lead,below:lead,sticky:true,strong([#L([Appendix],[Annexe]) #context numbering(it.numbering,..counter(heading).at(it.location())). #it.body]))
      s("appendix")
    }
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details()}
  else if mode=="figures"{capture(core-body(),only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture(core-body(),only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover()}
  else if mode=="disclosures"{disclosure()}
  else{
    details()
    if has(meta.title) and (has(s("abstract")) or has(s("abstract-background")) or has(s("body"))){pagebreak(weak:true)}
    abstract()
    if has(s("body")) and (has(s("abstract")) or has(s("abstract-background"))){pagebreak(weak:true)}
    capture(core-body())
    if has(s("key-messages")){heading(numbering:none,L([Key messages],[Messages clés]));set list(indent:0pt);s("key-messages")}
    if has(s("third-language-abstract")) or has(m("third_language_title")){heading(numbering:none,L([Third-language summary],[Résumé en langue tierce]));if has(m("third_language_title")){block(strong(m("third_language_title")))};s("third-language-abstract")}
    declaration("data-availability",L([Data availability],[Disponibilité des données]))
    declaration("ai-disclosure",L([AI disclosure],[Déclaration d’utilisation de l’IA]))
    if mode=="complete"{disclosure()}else if named and ("acknowledgements","funding","conflict-of-interest","author-contributions").any(k=>has(s(k))){block(L([Acknowledgments and disclosures are supplied separately.],[Les remerciements et les déclarations sont fournis séparément.]))}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if mode=="complete"{
      context if query(<asj-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<asj-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true)}
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else if has(s("appendix")) or has(s("supplementary")){block(L([Supplementary material is supplied separately.],[Les documents supplémentaires sont fournis séparément.]))}
  }
}
