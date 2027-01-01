#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let venue="Journal of Homotopy and Related Structures"
  let de=meta.lang_code=="de"
  let fr=meta.lang_code=="fr"
  let msg(en,ger,fra)=if de{ger}else if fr{fra}else{en}
  let msc=meta.at("msc",default:"")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:(..nums)=>if nums.pos().len()<=3{numbering("1.1",..nums.pos())}else{""})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:msg([Fig.],[Abb.],[Fig.]))
  show figure.where(kind:table):set figure(supplement:msg([Table],[Tab.],[Tableau]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("phil-table-note").update(0)
    {
      show footnote:f=>{
        counter("phil-table-note").step()
        context{let mark=numbering("a",counter("phil-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<phil-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<phil-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    let chosen=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false) or (chosen.len()==0 and a==fallback){details.push(msg("Corresponding author","Korrespondierende Person","Auteur correspondant"))}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section(msg("Contact details","Kontaktdaten","Coordonnées"),"contact-details")
  }
  let title-note(key)=if present(key){footnote(numbering:n=>"")[#s(key)]}
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,msg([References],[Literatur],[Références]))
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  let title-page()={
    title();identity()
    title-note(if named{"source-note"}else{"source-note-blind"})
    if named{section(msg("Acknowledgements","Danksagung","Remerciements"),"acknowledgements");section(msg("Author note","Autorennotiz","Note de l’auteur"),"author-note")}
  }
  let portal()={
    for (label,k) in ((msg("Funding","Förderung","Financement"),"funding"),(msg("Ethics approval","Ethikvotum","Approbation éthique"),"ethics"),(msg("Consent","Einwilligung","Consentement"),"consent"),(msg("Data availability","Datenverfügbarkeit","Disponibilité des données"),"data-availability"),(msg("Materials availability","Materialverfügbarkeit","Disponibilité du matériel"),"materials-availability"),(msg("Code availability","Codeverfügbarkeit","Disponibilité du code"),"code-availability"),(msg("Author contributions","Autorenbeiträge","Contributions des auteurs"),"author-contributions"),(msg("Competing interests","Interessenkonflikte","Conflits d’intérêts"),"conflicts")){
      section(label,if named{k}else{k+"-blind"})
    }
  }
  let front()={
    section(msg("Abstract","Zusammenfassung","Résumé"),"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*#msg("Keywords","Schlüsselwörter","Mots-clés"):* #meta.keywords_list.join(" · ")])}
    if has(msc){block([*MSC:* #msc])}
    if de or fr or present("translated-abstract"){heading(numbering:none,if de or fr{"Abstract"}else{"Additional abstract"});{set text(lang:"en");s("translated-abstract")}}
  }
  let supplement()={
    title();block(venue);identity();heading(numbering:none,msg([Supplementary material],[Onlinematerial],[Matériel supplémentaire]))
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");section(msg("Supplementary material captions","Legenden zum Onlinematerial","Légendes du matériel supplémentaire"),"supplementary-caption")
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{title();identity();if named{section(msg("Cover letter","Begleitschreiben","Lettre de soumission"),"cover-letter");if has(meta.at("suggested_editor",default:"")){block([#msg("Suggested editor","Vorgeschlagener Editor","Éditeur suggéré"): #meta.suggested_editor])}};return}
  if mode=="declarations"{title();identity();portal();return}
  if mode=="supplement"{supplement();references();return}
  title-page();front();counter(footnote).update(0)
  let b=s("body")
  let items=if has(b){b.at("children",default:(b,))}else{()}
  let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methoden],[Methode],[Material und Methoden],[Méthodes],[Méthode],[Matériel et méthodes]))
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
  for (i,x) in items.enumerate(){if stop!=none and i==stop{section(msg("AI use declaration","Erklärung zur KI-Nutzung","Déclaration d’utilisation de l’IA"),if named{"ai-declaration"}else{"ai-declaration-blind"})};x}
  if stop==none{section(msg("AI use declaration","Erklärung zur KI-Nutzung","Déclaration d’utilisation de l’IA"),if named{"ai-declaration"}else{"ai-declaration-blind"})}
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:msg([Appendix],[Anhang],[Annexe]),numbering:"A.1");counter(heading).update(0);s("appendix")}}
  let decls=((msg("Funding","Förderung","Financement"),"funding"),(msg("Ethics approval","Ethikvotum","Approbation éthique"),"ethics"),(msg("Consent","Einwilligung","Consentement"),"consent"),(msg("Data availability","Datenverfügbarkeit","Disponibilité des données"),"data-availability"),(msg("Materials availability","Materialverfügbarkeit","Disponibilité du matériel"),"materials-availability"),(msg("Code availability","Codeverfügbarkeit","Disponibilité du code"),"code-availability"),(msg("Author contributions","Autorenbeiträge","Contributions des auteurs"),"author-contributions"),(msg("Competing interests","Interessenkonflikte","Conflits d’intérêts"),"conflicts"))
  if decls.any(x=>present(if named{x.at(1)}else{x.at(1)+"-blind"})){
    heading(numbering:none,msg([Statements and Declarations],[Erklärungen],[Déclarations]))
    for (label,k) in decls{section(label,if named{k}else{k+"-blind"})}
  }
  section(msg("Additional notes","Weitere Anmerkungen","Notes supplémentaires"),"notes")
  references()
  let editor=meta.at("suggested_editor",default:"")
  if named and mode=="complete" and (present("cover-letter") or has(editor)){
    section(msg("Cover letter","Begleitschreiben","Lettre de soumission"),"cover-letter")
    if has(editor){block([#msg("Suggested editor","Vorgeschlagener Editor","Éditeur suggéré"): #editor])}
  }
  section(msg("Additional figure legends","Weitere Abbildungslegenden","Légendes complémentaires"),"figure-legends");section(msg("Table legends","Tabellenlegenden","Notes de tableaux"),"table-legends")
  if mode!="complete" or not present("supplement"){section(msg("Supplementary material captions","Legenden zum Onlinematerial","Légendes du matériel supplémentaire"),"supplementary-caption")}
  if present("supplement") and mode=="complete"{pagebreak(weak:true);supplement()}
}
