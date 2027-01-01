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
  set page(paper:"a4",margin:(x:32mm,y:28mm),numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:(amount:1em,all:false),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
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
  show footnote.entry:f=>context{if not query(<amq-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("amq-table-note").update(0)
    {
      show footnote:f=>{
        counter("amq-table-note").step()
        context{let mark=numbering("a",counter("amq-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<amq-table-note>]}
      }
      body
    }
    context{let ns=query(selector(<amq-table-note>).after(start).before(here()));for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])};if ns.len()>0{counter(footnote).update(n=>n - ns.len())}}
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
  let title()=block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
  let identities()=if named{
    set par(first-line-indent:0pt,justify:false)
    let marked=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}]).join(", ");parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors{
      let other=("department","location","address","country").map(k=>a.at(k,default:"")).filter(has).dedup()
      if other.len()>0{[#a.name: #other.join(", ")];parbreak()}
      if a in contacts and has(a.at("email",default:"")){[#a.name: #link("mailto:"+a.email,a.email)];parbreak()}
      if has(a.at("orcid",default:"")){[#a.name, ORCID: #a.orcid];parbreak()}
    }
  }
  let front()={
    title();identities()
    if has(safe("source-note")){footnote(numbering:n=>"")[#safe("source-note")]}
    field("acknowledgements",l([Acknowledgements],[Remerciements]))
  }
  let abstracts()={
    if has(s("abstract")){
      heading(numbering:none,l([Abstract],[Résumé]))
      set text(lang:if fr{"fr"}else{"en"})
      s("abstract");parbreak()
    }
    if has(s("abstract-translation")){
      heading(numbering:none,l([Résumé],[Abstract]))
      set text(lang:if fr{"en"}else{"fr"})
      s("abstract-translation");parbreak()
    }
    if meta.keywords_list.len()>0{[#strong(l([Keywords],[Mots-clés])): #meta.keywords_list.join("; ")];parbreak()}
    if has(g("msc")){[#strong(l([Mathematics Subject Classification],[Classification mathématique par matières])): #g("msc")];parbreak()}
  }
  let body()={
    let b=s("body")
    let parts=if has(b){b.at("children",default:(b,))}else{()}
    let mi=parts.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("methods","method","méthodes","méthode","methodology","méthodologie"))
    let stop=if mi==none{parts.len()}else{let k=parts.slice(mi+1).position(x=>x.func()==heading and x.at("depth",default:1)==1);if k==none{parts.len()}else{mi+1+k}}
    let ai()=if has(safe("ai-declaration")){heading(level:2,numbering:none,l([AI use declaration],[Déclaration d’utilisation de l’IA]));safe("ai-declaration");parbreak()}
    for (i,x) in parts.enumerate(){if i==stop{ai()};x}
    if stop==parts.len(){ai()}
    s("figures");s("tables")
  }
  let declarations()={
    let items=(("funding",l([Funding],[Financement]),false),("competing-interests",l([Competing interests],[Conflits d’intérêts]),true),("author-contributions",l([Author contributions],[Contributions des auteurs]),false),("data-availability",l([Data availability],[Disponibilité des données]),false),("code-availability",l([Code availability],[Disponibilité du code]),false),("ethics",l([Ethics approval],[Approbation éthique]),false),("consent",l([Consent],[Consentement]),false))
    if named or items.any(x=>has(safe(x.first()))){
      heading(numbering:none,l([Statements and Declarations],[Déclarations]))
      for (k,t,required) in items{field(k,t,required:required,level:2)}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([References],[Références]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:5pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let supp()={
    heading(numbering:none,l([Supplementary information],[Informations supplémentaires]));title();identities()
    [Annales mathématiques du Québec];parbreak()
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    s("supplement");if mode=="supplement"{s("supplementary-caption")}
  }
  let cover()=if named{heading(numbering:none,l([Cover letter],[Lettre de soumission]));title();identities();s("cover-letter")}
  if mode=="title"{front()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supp();refs()}
  else{
    front();abstracts();counter(footnote).update(0);body()
    if has(s("appendix")){let a=s("appendix");if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading(numbering:none,l([Appendix],[Annexe]))};a}
    declarations()
    if has(s("supplementary-caption")){heading(numbering:none,l([Supplementary information captions],[Légendes des informations supplémentaires]));s("supplementary-caption")}
    else if has(s("supplement")) and mode=="main"{block(l([Supplementary information accompanies this manuscript.],[Des informations supplémentaires accompagnent cet article.]))}
    refs()
    if mode=="complete"{
      if has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }
  }
}
