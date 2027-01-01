#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let de=meta.lang_code=="de"
  let tr(en,ger)=if de{ger}else{en}
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let research=meta.at("article_type",default:"research")=="research"
  let lead=8.7pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+3pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Fig.],[Abb.]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tab.]))
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show figure.caption:set par(spacing:5pt,leading:5pt)
  show table.cell:set par(spacing:4pt,leading:4pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:16pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>v.at("name",default:"")).filter(has).dedup()
      let details=units+("degree","department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push(tr("Present address: ","Derzeitige Anschrift: ")+a.present_address)}
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push(tr("Corresponding author","Korrespondenz"))}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    for (k,l) in (("author_degrees",tr([Academic degrees],[Akademische Grade])),("correspondence_address",tr([Postal address],[Postanschrift])),("correspondence_phone",tr([Telephone],[Telefon])),("correspondence_fax",[Fax])){if has(meta.at(k,default:"")){block([#l: #meta.at(k)])}}
    section(tr("Contact details","Kontakt"),"contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr([References],[Literatur]))
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let abstract()={
    let parts=((tr([Introduction],[Einleitung]),s("abstract-background")),(tr([Patients or Materials and Methods],[Patient*innen oder Material und Methoden]),s("abstract-methods")),(tr([Results],[Ergebnisse]),s("abstract-results")),(tr([Conclusions],[Schlussfolgerung]),s("abstract-conclusions")))
    if present("abstract") or parts.any(x=>has(x.last())){
      heading(numbering:none,tr([Abstract],[Zusammenfassung]))
      if research{if present("abstract"){s("abstract");parbreak()};for (l,v) in parts{if has(v){[*#l:* #v];parbreak()}}}
      else{(s("abstract"),..parts.map(x=>x.last())).filter(has).join([ ])}
    }
    if meta.keywords_list.len()>0{block([*#tr("Key words","Schlüsselwörter"):* #meta.keywords_list.join("; ")])}
  }
  let body-table(body)=context{
    let start=here()
    counter("gebfra-tab-note").update(0)
    {
      show footnote:f=>{
        counter("gebfra-tab-note").step()
        context{let mark=str(counter("gebfra-tab-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<gebfra-table-note>]}
      }
      body
    }
    context{let ns=query(selector(<gebfra-table-note>).after(start).before(here()));for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])};if ns.len()>0{counter(footnote).update(n=>n - ns.len())}}
  }
  show footnote.entry:e=>context{if not query(<gebfra-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<gebfra-source-note>).any(m=>m.value==e.note.location()){e}}
  let collect(content,only:false)={
    let capture-one(f)=context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<gebfra-art>])
      if not only{block([#f.supplement #if n!=none{n} #if f.kind==table{tr([appears after the references.],[steht nach den Literaturangaben.])}else{tr([is submitted separately.],[wird separat eingereicht.])}])}
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<gebfra-art>#if not only{block(tr([Table appears after the references.],[Die Tabelle steht nach den Literaturangaben.]))}])
    if only{show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none;set heading(bookmarked:false,outlined:false);show image:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<gebfra-source-note>])};content}else{content}
  }
  let art(kind,display:true,main:false)=context{
    let xs=query(<gebfra-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if xs.len()>0{
      if main{pagebreak(weak:true)}
      heading(numbering:none,if kind==table{tr([Tables],[Tabellen])}else if display{tr([Figures],[Abbildungen])}else{tr([Figure legends],[Abbildungslegenden])})
      for (i,x) in xs.enumerate(){
        if display{
          if i>0{pagebreak(weak:true)}
          if kind==table{if x.n!=none or has(x.title){block(width:100%,sticky:true,[#strong[#tr("Table","Tab.") #x.n] #x.title])};body-table(x.body)}
          else{if x.n!=none{block([#tr("Fig.","Abb.") #x.n])};align(center,x.body)}
        }else{if x.n!=none or has(x.title){block(width:100%,[#strong[#tr("Fig.","Abb.") #x.n] #x.title])}}
        if kind==table or not display{if has(x.translated){block(x.translated)};if has(x.note){block(x.note)};if has(x.footnotes){x.footnotes}}
      }
    }
    if kind==image and not display{section(tr("Additional figure legends","Weitere Abbildungslegenden"),"figure-legends")}
  }
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="supplement"{title();identity();section(tr("Supplementary material","Zusatzmaterial"),"supplement");section(tr("Supplementary captions","Zusatzlegenden"),"supplementary-caption");references();return}
  if mode in ("tables","figures","legends"){
    title();set footnote.entry(separator:none)
    collect({s("body");s("appendix");s("figures");s("tables")},only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends");return
  }
  title();identity();abstract()
  collect({s("body");s("figures");s("tables")
    if present("appendix"){{set heading(supplement:tr([Appendix],[Anhang]),numbering:"A.1");counter(heading).update(0);s("appendix")}}
  })
  section(tr("Ethics approval","Ethikvotum"),safe("ethics"));section(tr("Informed consent","Einwilligung"),safe("consent"));section(tr("Trial registration","Studienregistrierung"),safe("trial-registration"));section(tr("Animal care","Tierschutz"),safe("animal-care"))
  section(tr("Conflict of Interest","Interessenkonflikt"),safe("conflicts"))
  if named{section(tr("Acknowledgements","Danksagung"),"acknowledgements")}
  section(tr("Funding","Förderung"),safe("funding"))
  if named{section(tr("Author contributions","Beiträge der Autor*innen"),"author-contributions")}
  section(tr("AI use declaration","KI-Nutzungserklärung"),safe("ai-declaration"));section(tr("Data availability","Datenverfügbarkeit"),safe("data-availability"));section(tr("Additional notes","Anmerkungen"),"notes")
  references()
  art(image,display:false,main:true)
  art(table,main:true)
  section(tr("Table legends","Tabellenlegenden"),"table-legends")
  if mode=="complete"{art(image,display:true,main:true)}
  if present("supplement"){if mode=="complete"{section(tr("Supplementary material","Zusatzmaterial"),"supplement")}else{block(tr([Supplementary material is submitted separately.],[Zusatzmaterial wird separat eingereicht.]))}}
  section(tr("Supplementary captions","Zusatzlegenden"),"supplementary-caption")
  if named and present("cover-letter"){if mode=="complete"{section(tr("Cover letter","Anschreiben"),"cover-letter")}else{block(tr([Cover letter is submitted separately.],[Das Anschreiben wird separat eingereicht.]))}}
}
