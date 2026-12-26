#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let author=if named {meta.authors.map(a=>a.name).filter(x=>x!="" and x!=none).join(", ")} else {""}
  let degree=g("degree",default:"master")
  let doctor=degree!="master"
  let dental=degree=="doctor-dent"
  let lang=g("language",default:"de")
  let de=lang=="de"
  let tr(a,b,c,d)=if de {a} else if lang=="fr" {c} else if lang=="it" {d} else {b}
  let sz=if doctor {12pt} else {11pt}
  let lead=sz/2
  let next()=pagebreak(weak:true)
  let c(t)=block(width:100%,align(center,t))
  let h0(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set page(paper:"a4",margin:20mm,numbering:none)
  set text(font:if doctor {latin-serif} else {latin-sans},size:sz,lang:lang,region:if lang=="en" {"GB"} else {"CH"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead)
  {
    set text(font:latin-sans,size:12pt,lang:if doctor or de {"de"} else {"en"})
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:5pt)
    if doctor {
      v(8mm)
      if dental {
        c(text(size:14pt,weight:"bold",[Aus den Zahnmedizinischen Kliniken der Universität Bern]))
      }
      if g("institute")!="" {c(g("institute"))}
      v(1fr)
      if named and g("director")!="" {c([#g("director_title",default:"Direktor"): #g("director")])}
      v(1fr)
      if named and (g("advisor")!="" or g("second_advisor")!=""){
        c([Arbeit unter der Leitung von:])
        if g("advisor")!="" {c(g("advisor"))}
        if g("second_advisor")!="" {c(g("second_advisor"))}
      }
      v(1fr)
      c(text(size:16pt,weight:"bold",meta.title))
      v(1.5fr)
      c(strong([Inaugural-Dissertation zur Erlangung der Doktorwürde der #if dental {[Zahnmedizin]} else {[Humanmedizin]} der Medizinischen Fakultät der Universität Bern]))
      v(1fr)
      if named and author not in (none, "") {c([vorgelegt von]);v(6mm);c(author)}
      v(1fr)
      if named and g("origin")!="" {c(g("origin"))}
      if g("publication_state") not in ("","unpublished") and g("publication")!="" {
        v(5mm)
        c([#if g("publication_state")=="accepted" {[Akzeptiert zur Publikation im Journal]} else if g("publication_state")=="published" {[Publiziert im Journal]} else {[Sonderdruck aus der Zeitschrift]} #g("publication")])
      }
      v(12mm)
    } else {
      v(if de {42mm} else {30mm})
      if de {c(text(size:14pt,weight:"bold",[Medizinische Fakultät der Universität Bern]));v(6pt)}
      c(text(size:14pt,weight:"bold",if de {[MASTERARBEIT]} else {[MASTER THESIS]}))
      v(8pt)
      c(if de {[zur Erlangung des akademischen Grades]} else {[Awarding the academic title of]})
      c([Master of Medicine (M Med)])
      if not de {v(10mm);c(text(size:14pt,weight:"bold",[Medical Faculty, University of Bern]))}
      v(1fr)
      c(text(size:20pt,meta.title))
      if g("study_design")!="" {v(4pt);c(text(size:14pt,g("study_design")))}
      v(7pt)
      if named and author not in (none, "") {
        c(if de {[Vorgelegt am #g("submission_date") von]} else {[Master Thesis submitted by]})
        c(text(size:14pt,weight:"bold",author))
        if g("student_id")!="" {c(text(size:11pt,if de {[Matrikelnummer #g("student_id")]} else {[Immatriculation No. #g("student_id")]}))}
      }
      if not de {
        if g("submission_date")!="" {v(3pt);c([Handed in #g("submission_date")])}
        c([For the degree of])
        c(text(size:18pt,[Master of Medicine (M med)]))
      }
      v(1fr)
      if named {
        if g("advisor")!="" {
          c([#if de {[Betreuung:]} else {[Supervisor:]} #g("advisor")])
          if g("advisor_unit")!="" {c(g("advisor_unit"))}
          if not de {c([Medical Faculty of the University of Bern])}
        }
        if g("second_advisor")!="" {
          v(5pt)
          c([#if de {[Arbeit unter Leitung von:]} else {[Co-Advisor:]} #g("second_advisor")])
          if g("second_unit")!="" {c(g("second_unit"))}
          if not de {c([Medical Faculty of the University of Bern])}
        }
      }
      v(7mm)
    }
  }
  next()
  if doctor {
    {
      set text(font:latin-sans,size:12pt,weight:"bold",lang:"de")
      set par(justify:false,leading:3.8pt,spacing:0pt)
      v(67pt)
      c([Von der Medizinischen Fakultät der Universität Bern auf Antrag der#linebreak() Dissertationskommission als Dissertation genehmigt.])
      v(54pt)
      align(left,[Promotionsdatum:])
      v(70pt)
      align(right,[Der Dekan der Medizinischen Fakultät:])
    }
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(right,counter(page).display("1")))
  set heading(numbering:"1.1",supplement:tr([Abschnitt],[Section],[Section],[Sezione]))
  show heading: set text(size:sz,weight:"bold")
  show heading: set block(sticky:true,above:sz,below:lead)
  show heading: set par(first-line-indent:0pt)
  show heading.where(level:1): set text(size:sz + 3pt)
  show heading.where(level:2): set text(size:sz + 1pt)
  if doctor and has("abstract"){h0(tr([Zusammenfassung],[Abstract],[Résumé],[Riassunto]));s("abstract");next()}
  if doctor and has("abstract-en"){h0([Abstract]);s("abstract-en");next()}
  if named and has("acknowledgements"){h0(tr([Danksagung],[Acknowledgments],[Remerciements],[Ringraziamenti]));s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).len()>0 {
    h0(tr([Inhaltsverzeichnis],[Table of Contents],[Table des matières],[Indice]),listed:false)
    {set par(justify:false,first-line-indent:0pt);outline(title:none,depth:3)}
    next()
  }
  show figure.where(kind:image): set figure(supplement:tr([Abbildung],[Figure],[Figure],[Figura]),numbering:"1")
  show figure.where(kind:table): set figure(supplement:tr([Tabelle],[Table],[Tableau],[Tabella]),numbering:"1")
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:sz - 1pt)
  show figure.caption: cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure: set block(above:lead,below:lead)
  if has("symbols"){h0(tr([Abkürzungsverzeichnis],[List of Abbreviations],[Liste des abréviations],[Elenco delle abbreviazioni]));s("symbols");next()}
  counter(heading).update(0)
  set table(align:left+top)
  show table.cell: set align(left+top)
  show table.cell: set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:tr([Gleichung],[Equation],[Équation],[Equazione]))
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(leading:3pt,first-line-indent:0pt)
  {set par(spacing:lead+sz*.5);s("body")}
  if has("bibliography") or has("bib_manual"){
    next()
    h0(tr([Literaturverzeichnis],[References],[Bibliographie],[Bibliografia]))
    render-bib(s("bibliography"),size:sz,leading:lead,hanging-indent:5mm)
  }
  if has("ai-documentation") or has("ai-disclosure"){
    next()
    h0(tr([Hilfsmittel (z. B. KI)],[Tools and aids (e.g. AI)],[Outils et aides (p. ex. IA)],[Strumenti e ausili (es. IA)]))
    s("ai-documentation")
    s("ai-disclosure")
  }
  if not doctor and has("abstract"){
    next()
    h0(tr([Zusammenfassung: Executive Summary],[Executive Summary],[Résumé],[Sommario]))
    s("abstract")
  }
  if not doctor and has("abstract-en"){next();h0([Executive Summary (English)]);s("abstract-en")}
  if has("appendix"){
    next()
    h0(tr([Anhang],[Appendix],[Annexe],[Appendice]))
    counter(heading).update(0)
    {set par(spacing:lead+sz*.5);set heading(numbering:"A.1",supplement:tr([Anhang],[Appendix],[Annexe],[Appendice]));s("appendix")}
  }
  if named and not doctor {
    next()
    set text(font:latin-sans,size:if de {12pt} else {11pt},lang:if de {"de"} else {"en"})
    set par(justify:false,leading:2pt,spacing:14pt,first-line-indent:0pt)
    h0(if de {[Erklärung]} else {[Declaration of Authorship]})
    if has("declaration"){s("declaration")} else if de {
      [Ich erkläre hiermit, dass ich diese Arbeit selbständig verfasst und keine anderen als die angegebenen Hilfsmittel benutzt habe.]
      parbreak()
      [Alle Stellen, die wörtlich oder sinngemäss aus Quellen entnommen wurden, habe ich als solche kenntlich gemacht. Mir ist bekannt, dass andernfalls der Senat gemäss dem Gesetz über die Universität Bern zum Entzug des auf Grund dieser Arbeit verliehenen Titels berechtigt ist.]
      parbreak()
      [Falls ich als Hilfsmittel Künstliche Intelligenz verwendet habe, habe ich sämtliche Elemente, die ich von einer Künstlichen Intelligenz übernommen habe, als solche deklariert. Ich habe die genaue Bezeichnung der verwendeten Technologie angegeben, sowie die Suchbegriffe «Prompts» bezeichnet, die ich dafür verwendet habe. Mir ist bekannt, dass andernfalls die Arbeit mit der Note 1 bewertet wird.]
    } else {
      [I herewith confirm that I wrote this thesis without external help and that I did not use any resources other than those indicated.]
      parbreak()
      [I have clearly acknowledged all parts of the text where material from other sources has been used, either verbatim or paraphrased. I am aware that non-compliance with the above statement may lead to withdrawal of the academic title granted on the basis of this master’s thesis by the Senate, according to the law governing the University of Bern.]
      parbreak()
      [If I use artificial intelligence as an aid, I must declare all elements that derive from it. I must list the name of the technology as well as the search terms "prompts" that I have used. I am aware that otherwise the thesis will receive the grade 1.]
    }
    v(18mm)
    [Datum und Unterschrift des/der Studierenden]
  }
}
