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
  let venue="Politische Vierteljahresschrift"
  let de=meta.lang_code.starts-with("de")
  let tr(en,deutsch)=if de{deutsch}else{en}
  let article=meta.at("article_type",default:"research")
  let kind=if article=="note"{[Research Note]}else if article=="review"{tr([Literature review],[Literaturübersicht])}else{tr([Research article],[Fachartikel])}
  let translated-title=meta.at("translated_title",default:"")
  let translated-keywords=meta.at("translated_keywords",default:"")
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
  show figure.where(kind:image):set figure(supplement:tr([Fig.],[Abb.]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabelle]))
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
  let title()={block(kind);if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}}
  let abstracts()={
    section(tr("Abstract","Zusammenfassung"),"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*#tr("Keywords","Schlüsselwörter"):* #meta.keywords_list.join(" · ")])}
    if has(translated-title){block(width:100%,above:8pt,below:6pt,text(lang:tr("de","en"),weight:"bold",translated-title))}
    if present("abstract-en"){
      set text(lang:"en")
      section([Abstract],"abstract-en")
    }
    if present("abstract-de"){
      set text(lang:"de")
      section([Zusammenfassung],"abstract-de")
    }
    if has(translated-keywords){block(width:100%,text(lang:tr("de","en"),[*#tr("Schlüsselwörter","Keywords"):* #translated-keywords]))}
  }
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push(tr("Corresponding author","Korrespondenzautor/in"))}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section(tr("Contact details","Kontaktdaten"),"contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr("References","Literatur"))
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let declarations()={
    let pairs=((tr("Competing interests","Interessenkonflikte"),"conflicts"),(tr("Author contributions","Beiträge der Verfassenden"),"author-contributions"),(tr("Ethics approval","Ethikvotum"),"ethics"),(tr("Consent","Einwilligung"),"consent"),(tr("Data availability","Datenverfügbarkeit"),"data-availability"),(tr("Code availability","Codeverfügbarkeit"),"code-availability"))
    if true{
      heading(numbering:none,tr("Statements and Declarations","Erklärungen"))
      for (label,k) in pairs{
        if not (mode!="title" and k=="ai-declaration"){
          let key=if named{k}else{k+"-blind"}
          if k=="conflicts" and named or k=="data-availability"{heading(numbering:none,label);s(key);parbreak()}
          else{section(label,key)}
        }
      }
    }
  }
  if mode=="title"{title();identity();if named{section(tr("Title note","Titelanmerkung"),"source-note");if not de{section([Acknowledgements],"acknowledgements")};section(tr("Funding","Förderung"),"funding");section(tr("Author note","Anmerkung zu den Verfassenden"),"author-note")};abstracts();declarations();section(tr("AI use declaration","Erklärung zur Verwendung von KI"),if named{"ai-declaration"}else{"ai-declaration-blind"});return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none,tr("Supplementary material","Ergänzungsmaterial"));set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  let cover=named and (people.len()>0 or ("source-note","acknowledgements","funding","author-note","contact-details","conflicts","author-contributions","ethics","consent","data-availability","code-availability").any(present))
  if cover{title();identity();section(tr("Title note","Titelanmerkung"),"source-note");if not de{section([Acknowledgements],"acknowledgements")};section(tr("Funding","Förderung"),"funding");section(tr("Author note","Anmerkung zu den Verfassenden"),"author-note");declarations();pagebreak(weak:true)}
  title()
  if not named{section(tr("Title note","Titelanmerkung"),"source-note-blind")}
  abstracts()
  {
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methoden],[Methode],[Methodik],[Material und Methoden]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{section(tr("AI use declaration","Erklärung zur Verwendung von KI"),if named{"ai-declaration"}else{"ai-declaration-blind"})}
      x
    }
    if stop==none{section(tr("AI use declaration","Erklärung zur Verwendung von KI"),if named{"ai-declaration"}else{"ai-declaration-blind"})}
  }
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:tr([Appendix],[Anhang]),numbering:"A.1");counter(heading).update(0);s("appendix")}}
  if not named{section(tr("Funding","Förderung"),"funding-blind")}
  if not cover{declarations()}
  section(tr("Additional notes","Anmerkungen"),"notes")
  if de and named{section([Danksagung],"acknowledgements")}
  references()
  section(tr("Additional figure legends","Weitere Abbildungslegenden"),"figure-legends")
  section(tr("Table legends","Tabellenlegenden"),"table-legends")
  if present("supplement"){if mode=="complete"{section(tr("Supplementary material","Ergänzungsmaterial"),"supplement")}else{block(tr([Supplementary material is supplied separately.],[Das Ergänzungsmaterial wird separat eingereicht.]))}}
}
