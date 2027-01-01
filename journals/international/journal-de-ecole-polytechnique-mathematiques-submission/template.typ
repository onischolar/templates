#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let fr=meta.lang_code.starts-with("fr")
  let l(en,fr-text)=if fr{fr-text}else{en}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:40mm,y:43.5mm),numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:(amount:1em,all:false),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt)
  show footnote.entry:f=>context{if not query(<jep-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("jep-table-note").update(0)
    {
      show footnote:f=>{
        counter("jep-table-note").step()
        context{let mark=numbering("a",counter("jep-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jep-table-note>]}
      }
      body
    }
    context{let ns=query(selector(<jep-table-note>).after(start).before(here()));for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])};if ns.len()>0{counter(footnote).update(n=>n - ns.len())}}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(p.note)}
    }else{
      p.body;v(5pt,weak:true)
      if p.number!=none or p.title!=none{block(width:100%)[#if p.number!=none{[#strong(p.number) ]}#if p.title!=none{p.title}]}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  })
  let field(k,t,required:false,level:1)=if has(safe(k)) or named and required{
    heading(level:level,numbering:none,t);if has(safe(k)){safe(k)}
  }
  let title()=block(width:100%,below:12pt,sticky:true,align(center,text(size:13pt,weight:"bold",meta.title)))
  let author-names()=if named and authors.len()>0{block(width:100%,below:8pt,align(center,text(size:11pt,authors.map(a=>a.name).join(", "))))}
  let identities()=if named{
    set par(first-line-indent:0pt,justify:false)
    let marked=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")) and not fr{u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    if authors.len()>0{heading(numbering:none,l([Author information],[Informations sur les auteurs]))}
    for a in authors{
      let other=("department","location","address","country").map(k=>a.at(k,default:"")).filter(has).dedup()
      if other.len()>0{[#a.name: #other.join(", ")];parbreak()}
      if units(a).len()>0{[#a.name: #units(a).join("; ")];parbreak()}
      if has(a.at("email",default:"")){[#a.name: #link("mailto:"+a.email,a.email)#if a in contacts{l([ (Correspondence)],[ (Correspondance)])}];parbreak()}
      if has(a.at("orcid",default:"")){[#a.name, ORCID: #a.orcid];parbreak()}
    }
    s("author-details");s("author-note")
  }
  let front()={
    title();author-names()
    if has(safe("source-note")){footnote(numbering:n=>"")[#safe("source-note")]}

  }
  let abstracts()={
    if has(s("abstract")){
      block(inset:(x:10pt),width:100%,above:6pt,below:6pt,{set text(size:8pt,lang:if fr{"fr"}else{"en"});set par(first-line-indent:0pt,leading:3pt,spacing:3pt);strong(l([Abstract],[Résumé]));parbreak();s("abstract")})
    }
    if has(s("title-translation")) or has(s("abstract-translation")){
      block(inset:(x:10pt),width:100%,above:6pt,below:6pt,{set text(size:8pt,lang:if fr{"en"}else{"fr"});set par(first-line-indent:0pt,leading:3pt,spacing:3pt);if has(s("title-translation")){strong(s("title-translation"));parbreak()};if has(s("abstract-translation")){strong(l([Résumé],[Abstract]));parbreak();s("abstract-translation")}})
    }
    {set text(size:8pt);set par(first-line-indent:0pt,leading:3pt,spacing:3pt);if meta.keywords_list.len()>0{[#strong(l([Keywords],[Mots-clés])): #meta.keywords_list.join("; ")];parbreak()};if has(s("translated-keywords")){[#strong(l([Mots-clés],[Keywords])): #s("translated-keywords")];parbreak()};if has(g("msc")){[#strong(l([Mathematics Subject Classification],[Classification mathématique par matières])): #g("msc")];parbreak()}}
  }
  let body()={s("body");s("figures");s("tables")}
  let declarations()={
    let items=(("funding",l([Funding],[Financement]),false),("competing-interests",l([Competing interests],[Conflits d’intérêts]),false),("author-contributions",l([Author contributions],[Contributions des auteurs]),false),("data-availability",l([Data availability],[Disponibilité des données]),false),("code-availability",l([Code availability],[Disponibilité du code]),false),("ethics",l([Ethics approval],[Approbation éthique]),false),("consent",l([Consent],[Consentement]),false))
    if items.any(x=>has(safe(x.first()))){
      heading(numbering:none,l([Statements and Declarations],[Déclarations]))
      for (k,t,required) in items{field(k,t,required:required,level:2)}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([References],[Références]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:3pt,entry-spacing:4pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let supp()={
    heading(numbering:none,l([Supplementary information],[Informations supplémentaires]));title();identities()
    [Journal de l’École polytechnique — Mathématiques];parbreak()
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    s("supplement");s("supplementary-caption")
  }
  let cover()=if named{heading(numbering:none,l([Cover letter],[Lettre de soumission]));title();identities();s("cover-letter")}
  if mode=="title"{front();abstracts();identities()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supp();refs()}
  else{
    front();abstracts();counter(footnote).update(0);body()
    if has(s("appendix")){let a=s("appendix");if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading(numbering:none,l([Appendix],[Annexe]))};a}
    field("acknowledgements",l([Acknowledgements],[Remerciements]));field("ai-declaration",l([AI use disclosure],[Déclaration d’utilisation de l’IA]));declarations()
    if has(s("supplement")) or has(s("supplementary-caption")){heading(numbering:none,l([Supplementary information],[Informations supplémentaires]));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);{set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");s("supplementary-caption")}}
    refs();identities()
    if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }
}
