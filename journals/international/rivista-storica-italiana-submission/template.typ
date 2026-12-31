#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  let hr(en,local)=if meta.lang_code=="it"{local}else{en}
  let l(en,fr,de)=if meta.lang_code=="it"{("Acknowledgements":"Ringraziamenti","Ethics":"Etica","Data availability":"Disponibilità dei dati","Author contributions":"Contributi degli autori","AI disclosure":"Dichiarazione IA","Additional notes":"Note aggiuntive","Additional figure captions":"Didascalie aggiuntive","Additional table notes":"Note delle tabelle","Supplementary note":"Nota supplementare","Cover letter":"Lettera di accompagnamento","Table":"Tabella","Supplementary material is supplied separately.":"I materiali supplementari sono forniti separatamente.","Cover letter is supplied separately.":"La lettera è fornita separatamente.").at(en,default:en)}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=6pt
  set par(first-line-indent:1em,leading:lead,spacing:lead,justify:true)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:"1.")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set block(below:lead)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set block(below:lead)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:hr("Figure","Figura"))
  show figure.where(kind:table):set figure(supplement:hr("Table","Tabella"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:l("Description not supplied.","Description non fournie.","Beschreibung fehlt."))
  set table(inset:4pt,align:left+top)
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote.entry(gap:1.5pt,indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context if not query(<rsi-source-footnote>).any(m=>m.value==e.note.location()){e}
  let notes()=none
  show figure.where(kind:"algorithm"):set par(spacing:8.7pt)
  show figure.where(kind:"algorithm"):set block(above:8.7pt,below:8.7pt)
  show raw.where(block:true):set block(above:8.7pt,below:8.7pt)
  set math.equation(numbering:"(1)")
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set block(above:12pt,below:12pt)
  let sec(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let preliminary()=if mode in ("manuscript","complete","title") and (present("abbreviations") or (named and (present("acknowledgements") or present("funding")))){
    footnote(numbering: _=>"*", {s("abbreviations");if named{s("acknowledgements");s("funding")}})
  }
  let title()=block(width:100%,below:lead,align(center,{set par(first-line-indent:0pt);text(weight:"regular",size:16pt,meta.title);preliminary()}))
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    for a in people{
      block(emph(a.name))
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      for u in a.affiliation_list.map(v=>v.name).filter(has).dedup(){block(u)}
    }
  }
  let contacts()=if named{
    for a in people{
      let v=("department","address","location","email","phone","orcid","present_address").map(k=>a.at(k,default:"")).filter(has).dedup()
      if v.len()>0{block([#a.name: #v.join("; ")])}
    }
    let a=people.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if a==none{a=people.find(a=>has(a.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.email])}
    sec(hr("Contact details","Recapiti"),"contact-details");sec(hr("Author note","Nota sull’autore"),"author-note")
  }
  let abstract()={
    let italians=(if meta.lang_code=="it"{s("abstract")}else{none},s("abstract-it")).filter(has).dedup()
    if italians.len()>0{heading(numbering:none)[Riassunto];for c in italians{block(c)}}
    if meta.lang_code not in ("it","en") and present("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    let contents=(if meta.lang_code=="en"{s("abstract")}else{none},s("abstract-en")).filter(has).dedup()
    if contents.len()>0 or has(g("title_en")){
      heading(numbering:none)[Abstract]
      if has(g("title_en")){block(emph(g("title_en")))}else if meta.lang_code=="en"{block(emph(meta.title))}
      for c in contents{block(c)}
    }
    let kw=((if meta.lang_code=="en"{meta.keywords_list}else{()})+meta.keywords_en_list).dedup()
    if kw.len()>0{block([*Keywords:* #kw.join(", ")])}
    if meta.lang_code!="en" and meta.keywords_list.len()>0{block([#strong(hr("Keywords in original language","Parole chiave")): #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  let alts(x)={
    if x==none{return ()}
    if x.func()==image{return (x.at("alt",default:none),)}
    let c=x.at("children",default:());if x.has("body"){c.push(x.body)};c.map(alts).flatten()
  }
  let descriptions(x,t)=alts(x).filter(a=>has(a) and a!=number-text(t) and a!="Description not supplied.").dedup()
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Illustration")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:descriptions(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})))<rsi-art>])
      }else if not only{f}
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:descriptions(i,none)))<rsi-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<rsi-art>])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rsi-source-footnote>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind)=context{
    let rows=query(<rsi-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if i==0 and mode=="manuscript"{pagebreak(weak:true)}
      set par.line(numbering:none)
      if kind==table{
        if r.n!=none{block(sticky:true,[#l("Table","Tableau","Tabelle") #r.n. #r.title])}
        r.body
      }else{
        if i>0{pagebreak(weak:true)}
        if r.n!=none{block([Fig. #r.n])}
        align(center,r.body)
      }
      if kind==table{
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let legends()=context{
    let items=query(<rsi-art>).map(m=>m.value).filter(r=>r.kind==image)
    if items.len()>0{
      heading(numbering:none)[Figure captions]
      for r in items{
        if r.n!=none{block([Fig. #r.n. #r.title])}else{block([Uncaptioned illustration supplied separately.])}
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
        if mode=="captions"{block([*Alt text:* #if r.alt.len()>0{r.alt.join("; ")}else{[Alternative description required.]}])}
      }
    }
  }
  let body()={abstract();s("body");s("figures");s("tables");appendix()}
  let acknowledgment()=if named and (present("acknowledgements") or present("funding")){
    heading(numbering:none,l("Acknowledgements","Remerciements","Danksagung"));s("acknowledgements");s("funding");parbreak()
  }
  let statements()={
    if mode=="title" or mode=="complete"{if named{heading(numbering:none,hr("Competing interests","Conflitti di interesse"));if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[#hr("The author(s) declare none.","Gli autori dichiarano che non vi sono conflitti.")]}}else{sec(hr("Competing interests","Conflitti di interesse"),"conflicts-blind")}}else if not named{sec(hr("Competing interests","Conflitti di interesse"),"conflicts-blind")}else if present("conflicts") or g("no_conflicts",d:false){heading(numbering:none,hr("Competing interests","Conflitti di interesse"));if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[#hr("The author(s) declare none.","Gli autori dichiarano che non vi sono conflitti.")]}}
    sec(l("Ethics","Éthique","Ethik"),safe("ethics"))
    sec(l("Data availability","Disponibilité des données","Datenverfügbarkeit"),safe("data-availability"))
    sec(l("Author contributions","Contributions des auteurs","Autorenbeiträge"),safe("author-contributions"))
    sec(l("AI disclosure","Déclaration IA","KI-Erklärung"),safe("ai-use"))
  }
  let refs()={sec(hr("Manuscript sources","Fonti manoscritte"),"manuscript-sources");
    if present("bibliography") or present("bib_manual") or present("archival-sources") or present("newspaper-sources") or present("internet-sources"){
      heading(numbering:none,hr("Sources and literature","Bibliografia"))
      sec(hr("Sources","Fonti"),"archival-sources");sec(hr("Newspapers","Stampa"),"newspaper-sources");sec(hr("Internet sources","Risorse online"),"internet-sources");if present("bibliography") or present("bib_manual"){heading(level:2,numbering:none,hr("Literature","Studi"))}
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  if mode=="figures"{capture(body(),only:true);replay(image);notes();return}
  if mode=="tables"{capture(body(),only:true);replay(table);notes();return}
  if mode=="captions"{capture(body(),only:true);legends();sec(hr("Additional figure captions","Didascalie aggiuntive"),"figure-legends");notes();return}
  if mode=="supplement"{heading(hr("Supplementary material","Materiale supplementare"));set figure(numbering:"S1");s("supplement");s("supplementary");sec(hr("Supplementary references","Riferimenti supplementari"),"supplement-references");notes();return}
  title();counter(footnote).update(0);identity()
  if mode=="title"{contacts();sec(hr("Author biography","Biografia"),"biography");statements();sec(hr("Permissions","Autorizzazioni"),"permissions");notes();return}
  if mode=="cover"{contacts();heading(hr("Cover letter","Lettera di accompagnamento"));s(safe("cover-letter"));notes();return}
  let core()={abstract();s("body");s("figures");s("tables");statements();sec(l("Additional notes","Notes supplémentaires","Weitere Anmerkungen"),"notes");appendix();if mode=="complete"{contacts()}}
  core()
  if mode=="complete" or (has(g("style")) and g("style") not in ("https://cdn.jsdelivr.net/gh/onischolar/templates@main/journals/international/rivista-storica-italiana-submission/citation.csl","https://onischolar.com/styles/rivista-storica-italiana-submission","rivista-storica-italiana-submission")){refs()}else if present("bib_manual"){heading(numbering:none,hr("References","Bibliografia"));s("bib_manual")}
  if named{sec(hr("Author biography","Biografia"),"biography")}
  sec(l("Additional figure captions","Légendes supplémentaires","Weitere Abbildungslegenden"),"figure-legends")
  sec(l("Additional table notes","Notes de tableau supplémentaires","Weitere Tabellenhinweise"),"table-legends")
  sec(l("Supplementary note","Note supplémentaire","Ergänzende Anmerkung"),"supplementary-note")
  if named{sec(hr("Permissions","Autorizzazioni"),"permissions")}
  if mode=="complete"{if present("supplement") or present("supplementary") or present("supplement-references"){heading(hr("Supplementary material","Materiale supplementare"));s("supplement");s("supplementary");sec(hr("Supplementary references","Riferimenti supplementari"),"supplement-references")};if present(safe("cover-letter")){pagebreak(weak:true);heading(l("Cover letter","Lettre de présentation","Begleitschreiben"));s(safe("cover-letter"))}}
  else{if present("supplement") or present("supplementary") or present("supplement-references"){block(l("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément.","Ergänzungsmaterial wird separat eingereicht."))};if present(safe("cover-letter")){block(l("Cover letter is supplied separately.","La lettre de présentation est fournie séparément.","Das Begleitschreiben wird separat eingereicht."))}}
  notes()
}
