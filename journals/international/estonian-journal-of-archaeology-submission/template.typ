#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let de=meta.lang_code=="de"
  let l(en,ger)=if de{ger}else{en}
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right,header:if has(g("running_title")){align(right,text(size:9pt,g("running_title")))}else{none})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:if de{"DE"}else{"GB"},top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:l("Description not supplied.","Beschreibung fehlt."))
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt)
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode=="captions"
  show footnote.entry:e=>context{if not query(<eja-source-footnote>).any(m=>m.value==e.note.location()){e}}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=block(width:100%,below:6pt,align(center,strong(meta.title)))
  let identity()=if named{
    set par(leading:3.8pt,spacing:3.8pt)
    for a in people{
      block(strong(a.name))
      let units=a.affiliation_list.map(v=>v.name).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      let contact=("department","address","location","email","phone","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has).dedup()
      if contact.len()>0{block(contact.join("; "))}
    }
    let corr=people.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if corr==none{corr=people.find(a=>has(a.at("email",default:"")))}
    if corr!=none{block([#l("Correspondence","Korrespondenz"): #corr.name, #corr.email])}
    section(l("Contact details","Kontaktdaten"),"contact-details")
    section(l("Author note","Autorenhinweis"),"author-note")
  }
  let abstract()={section(l("Abstract","Zusammenfassung"),"abstract");if meta.keywords_list.len()>0{block([#strong(l("Keywords","Schlüsselwörter")): #meta.keywords_list.join(", ")])}}
  let summary()={
    let items=("summary","summary-en","summary-de").filter(present)
    if items.len()>0{
      heading(numbering:none,l("Summary for Estonian translation","Zusammenfassung für estnische Übersetzung"))
      for k in items{s(k);parbreak()}
    }
    if present("summary-et"){heading(numbering:none)[Kokkuvõte];{set text(lang:"et");s("summary-et")};parbreak()}
  }
  let appendix()=if present("appendix"){context{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
  }}
  let body()={abstract();s("body");s("figures");s("tables");appendix()}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,l("References","Literatur"))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let statements()={
    heading(numbering:none,l("Data availability statement","Erklärung zur Datenverfügbarkeit"))
    s(if named{"data-availability"}else{"data-availability-blind"})
    if named and ("acknowledgements","funding","publication-costs","author-contributions").any(present){
      heading(numbering:none,l("Acknowledgements","Danksagung"))
      for k in ("acknowledgements","funding","publication-costs","author-contributions"){if present(k){s(k);parbreak()}}
    }
    if present("supplementary-note") or present("supplement") or present("supplementary"){
      heading(numbering:none,l("Supplementary online data","Ergänzende Online-Daten"))
      if present("supplementary-note"){s("supplementary-note")}else{block(l("Supplementary online files are supplied separately.","Ergänzende Online-Dateien werden separat eingereicht."))}
    }
    section(l("AI disclosure","KI-Erklärung"),if named{"ai-use"}else{"ai-use-blind"})
    section(l("Data references","Datenreferenzen"),"data-references")
  }
  let cover()={
    heading(numbering:none,l("Covering letter","Begleitschreiben"))
    s(if named{"cover-letter"}else{"cover-letter-blind"})
    if named{section(l("Suggested reviewers","Vorgeschlagene Gutachter"),"suggested-reviewers")}
    heading(numbering:none,l("Originality","Originalität"))
    if g("confirm_originality",d:false){l("The authors confirm that the manuscript is not under consideration or published elsewhere.","Die Autoren bestätigen, dass das Manuskript nicht anderweitig eingereicht oder veröffentlicht ist.")}
    heading(numbering:none,l("Author approval","Zustimmung der Autoren"))
    if g("confirm_authors",d:false){l("All authors have approved the manuscript and agree to its submission.","Alle Autoren haben das Manuskript genehmigt und stimmen der Einreichung zu.")}
    heading(numbering:none,l("Conflict of interest","Interessenkonflikt"))
    let k=if named{"conflicts"}else{"conflicts-blind"}
    if present(k){s(k)}else if g("no_conflicts",d:false){l("The authors declare no conflict of interest.","Die Autoren erklären, dass kein Interessenkonflikt besteht.")}
    if named{section(l("Preprint information","Preprint-Informationen"),"preprint")}
  }
  let capture(content)={
    show figure.where(kind:image):set figure(alt:"Illustration")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((n:n,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<eja-caption>])
      }
    }
    show image:i=>pdf.artifact([#metadata((n:none,title:none,translated:none,note:none,footnotes:[]))<eja-caption>])
    show table:none
    show text:none
    show raw:none
    show heading:none
    show ref:none
    show math.equation:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<eja-source-footnote>])}
    show list:none
    show enum:none
    show parbreak:none
    show pagebreak:none
    content
  }
  if mode=="captions"{
    capture({body();summary()})
    heading(numbering:none,l("Illustration captions","Abbildungslegenden"))
    context{for row in query(<eja-caption>).map(m=>m.value){
      if row.n==none{block(l("Uncaptioned illustration","Abbildung ohne Legende"))}else{block([#strong(l("Fig.","Abb.")) #row.n. #row.title])}
      if row.translated!=none{block(row.translated)}
      if row.note!=none{block(row.note)}
      row.footnotes
    }}
    s("figure-legends");return
  }
  if mode=="supplement"{heading(numbering:none,l("Supplementary online data","Ergänzende Online-Daten"));s("supplement");s("supplementary");return}
  title()
  identity()
  if mode=="cover"{cover();return}
  if mode=="title"{abstract();return}
  body()
  section(l("Additional notes","Weitere Anmerkungen"),"notes")
  section(l("Additional table notes","Weitere Tabellenhinweise"),"table-legends")
  section(l("Additional illustration captions","Weitere Abbildungslegenden"),"figure-legends")
  statements();refs();summary()
  if mode=="complete"{if present("supplement") or present("supplementary"){heading(numbering:none,l("Supplementary online files","Ergänzende Dateien"));s("supplement");s("supplementary")};pagebreak(weak:true);cover()}
  else if present("cover-letter") or present("cover-letter-blind") or (named and (present("suggested-reviewers") or present("conflicts") or present("preprint"))){block(l("Covering letter is supplied separately.","Das Begleitschreiben wird separat eingereicht."))}
}
