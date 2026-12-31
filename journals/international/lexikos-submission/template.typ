#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let selected=g("manuscript_language",d:"auto")
  let lang=if selected=="auto"{meta.lang_code.split("-").first()}else{selected}
  let second=if lang=="en"{if g("translation_language",d:"af")=="en"{"af"}else{g("translation_language",d:"af")}}else{"en"}
  let words(k,l:lang)=(
    en:(abstract:"Abstract",keywords:"Keywords",notes:"Endnotes",refs:"References",dict:"Dictionaries",works:"Other literature",ack:"Acknowledgments",fund:"Funding",coi:"Competing interests",data:"Data availability",ai:"AI disclosure",method:"AI-assisted methods",supp:"Supplementary material",appendix:"Appendix",author:"Author note",fig:"Figure",table:"Table",count:"Word count",separate:"Supplementary material is supplied separately."),
    af:(abstract:"Opsomming",keywords:"Sleutelwoorde",notes:"Eindnote",refs:"Bronnelys",dict:"Woordeboeke",works:"Ander literatuur",ack:"Erkennings",fund:"Befondsing",coi:"Botsende belange",data:"Databeskikbaarheid",ai:"KI-verklaring",method:"KI-gesteunde metodes",supp:"Aanvullende materiaal",appendix:"Bylaag",author:"Outeursnota",fig:"Figuur",table:"Tabel",count:"Woordtelling",separate:"Aanvullende materiaal word afsonderlik voorsien."),
    nl:(abstract:"Samenvatting",keywords:"Trefwoorden",notes:"Eindnoten",refs:"Referenties",dict:"Woordenboeken",works:"Overige literatuur",ack:"Dankbetuiging",fund:"Financiering",coi:"Belangenconflicten",data:"Beschikbaarheid van gegevens",ai:"AI-verklaring",method:"AI-ondersteunde methoden",supp:"Aanvullend materiaal",appendix:"Bijlage",author:"Auteursnotitie",fig:"Figuur",table:"Tabel",count:"Aantal woorden",separate:"Aanvullend materiaal wordt afzonderlijk geleverd."),
    fr:(abstract:"Résumé",keywords:"Mots-clés",notes:"Notes de fin",refs:"Références",dict:"Dictionnaires",works:"Autres ouvrages",ack:"Remerciements",fund:"Financement",coi:"Conflits d’intérêts",data:"Disponibilité des données",ai:"Déclaration d’IA",method:"Méthodes assistées par IA",supp:"Matériel supplémentaire",appendix:"Annexe",author:"Note d’auteur",fig:"Figure",table:"Tableau",count:"Nombre de mots",separate:"Le matériel supplémentaire est fourni séparément."),
    de:(abstract:"Zusammenfassung",keywords:"Schlüsselwörter",notes:"Endnoten",refs:"Literaturverzeichnis",dict:"Wörterbücher",works:"Weitere Literatur",ack:"Danksagung",fund:"Finanzierung",coi:"Interessenkonflikte",data:"Datenverfügbarkeit",ai:"KI-Erklärung",method:"KI-gestützte Methoden",supp:"Ergänzendes Material",appendix:"Anhang",author:"Autorenanmerkung",fig:"Abbildung",table:"Tabelle",count:"Wortzahl",separate:"Ergänzendes Material wird separat bereitgestellt.")
  ).at(l,default:(:)).at(k,default:k)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=1.5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:5pt,first-line-indent:0pt,justify:false)
  show underline: e=>emph(e.body)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:9pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:words("table"))
  show figure.where(kind:image):set figure(supplement:words("fig"))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:5pt)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(left,[#strong[#c.supplement#if n!=none{[ #n]}:] #c.body]))
  }
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:5pt)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("lexikos-note").step()
    context{
      let n=counter("lexikos-note").get().first()
      [#super(link(label("lexikos-note-"+str(n)),str(n)))#metadata((n:n,body:f.body))<lexikos-note>]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let notes()=context{
    let items=query(<lexikos-note>).map(m=>m.value)
    if items.len()>0 or present("notes"){
      heading(numbering:none,words("notes"))
      for x in items{block(width:100%,[#metadata(none)#label("lexikos-note-"+str(x.n))#str(x.n). #x.body])}
      if present("notes"){s("notes")}
    }
  }
  let title()=if has(meta.title){block(width:100%,below:6pt,sticky:true,align(center,text(size:12pt,weight:"bold",meta.title)))}
  let ident()=if named{
    let corr=authors.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.position(a=>has(a.at("email",default:"")))}
    for (i,a) in authors.enumerate(){
      let info=(a.affiliation_list.map(u=>u.at("name",default:"")).join("; "),a.at("email",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("address",default:"")).filter(has)
      block(width:100%,align(center,[#a.name#if i==corr{super("*")}#if info.len()>0{[, #info.join("; ")]}]))
    }
    section(words("author"),"author-note")
  }
  let abstract()={
    if present("abstract"){block(width:100%,[#strong(words("abstract")): #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong(words("keywords")): #meta.keywords_list.join(", ")])}
    if has(g("translated_title")) or present("abstract-translation"){block(width:100%,text(lang:second,[#strong(words("abstract",l:second)):#if has(g("translated_title")){[ #strong(g("translated_title")).]}#if present("abstract-translation"){[ #s("abstract-translation")]}]))}
    if has(g("translated_keywords")){block(width:100%,text(lang:second,[#strong(words("keywords",l:second)): #g("translated_keywords")]))}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let main()={
    let body=s("body")
    let ai=s(safe("ai-methods"))
    if not has(ai){body}
    else{
      let parts=body.at("children",default:(body,))
      let i=parts.position(x=>x.func()==heading and ("method","méthod","metod","metode").any(k=>lower(number-text(x.body)).contains(k)))
      let item=block([#strong(words("method")): #ai])
      if i==none{body;item}else{parts.slice(0,i+1).join();item;parts.slice(i+1).join()}
    }
    s("figures");s("tables")
    if present("appendix"){{
      let unit=words("appendix")
      set heading(numbering:(..n)=>if n.pos().len()==1{[#unit #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:unit)
      counter(heading).update(0)
      s("appendix")
    }}
  }
  let refs()=if present("bibliography") or present("bib_manual") or present("dictionaries"){
    heading(numbering:none,words("refs"))
    if present("dictionaries"){heading(numbering:none,level:2,words("dict"));s("dictionaries")}
    if present("bibliography") or present("bib_manual"){
      if present("dictionaries"){heading(numbering:none,level:2,words("works"))}
      if present("bibliography"){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:5pt,hanging-indent:.5cm)}else{s("bib_manual")}
    }
  }
  if mode=="supplement"{title();section(words("supp"),"supplement");notes();refs()}
  else{
    title();ident();abstract();main()
    if has(g("word_count")){block([#words("count"): #g("word_count")])}
    if named{section(words("ack"),"acknowledgements");section(words("fund"),"funding")}
    section(words("coi"),safe("conflicts"));section(words("data"),safe("data-availability"));section(words("ai"),safe("ai-declaration"))
    notes();refs()
    if mode=="complete"{section(words("supp"),"supplement")}
    else if present("supplement"){block(words("separate"))}
  }
}
