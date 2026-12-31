#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","application")
  let people=if named{meta.authors}else{()}
  let l(en,fr,de)=if meta.lang_code=="sl"{( "Acknowledgements":"Zahvala", "Ethics":"Etika", "Data availability":"Dostopnost podatkov", "Author contributions":"Prispevki avtorjev", "AI disclosure":"Izjava o uporabi UI", "Supplementary material is supplied separately.":"Dodatno gradivo je predloženo ločeno.", "Cover letter is supplied separately.":"Spremno pismo je predloženo ločeno.").at(en,default:en)}else{en}
  let sl(en,si)=if meta.lang_code=="sl"{si}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=8.7pt
  set par(first-line-indent:0pt,leading:lead,spacing:20.7pt,justify:true)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:2):set block(below:0pt)
  show heading.where(level:3):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set block(below:0pt)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:sl("Figure","Slika"))
  show figure.where(kind:table):set figure(supplement:sl("Table","Tabela"))
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:c=>context [#strong([#c.supplement #c.counter.display(c.numbering):]) #emph(c.body)]
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:l("Description not supplied.","Description non fournie.","Beschreibung fehlt."))
  set table(inset:4pt,align:left+top)
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt)
  set footnote.entry(gap:0pt,indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context if not query(<bv-source-footnote>).any(m=>m.value==e.note.location()){e}
  set math.equation(numbering:"(1)")
  let sec(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:lead,align(left,{
    set par(first-line-indent:0pt)
    text(size:16pt,weight:"bold",meta.title)
    if mode not in ("title","cover","application"){let fk=if named{"funding"}else{"funding-blind"};if present(fk){footnote(s(fk))}}
    for (code,other) in (("sl",g("title_sl")),("en",g("title_en"))){if has(other) and other!=meta.title{block(text(size:16pt,weight:"bold",lang:code,other))}}
  }))
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    block(people.map(a=>a.name).join([, ],last:[ and ]))
    if mode!="title"{for a in people{for u in a.affiliation_list.map(v=>v.name).filter(has).dedup(){block(u)}}}
  }
  let contacts()=if named{
    for a in people{
      let v=("department","address","location","email","phone","orcid","present_address").map(k=>a.at(k,default:"")).filter(has).dedup()
      if v.len()>0{block([#a.name: #v.join("; ")])}
    }
    let a=people.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if a==none{a=people.find(a=>has(a.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.email])}
    sec("Contact details","contact-details");sec("Author note","author-note")
  }
  let abstract()={
    let native=if meta.lang_code=="sl"{"sl"}else{"en"}
    for (code,label,keylabel) in (("sl","Povzetek","Ključne besede"),("en","Abstract","Keywords")){
      let abstracts=(if code==native{s("abstract")}else{none},s("abstract-"+code)).filter(has).dedup()
      if abstracts.len()>0{{set text(lang:code);heading(numbering:none,label);abstracts.join(parbreak())}}
      let words=(if native==code and meta.keywords_list.len()>0{meta.keywords_list.join(", ")}else{none},g("keywords_"+code)).filter(has).dedup()
      if words.len()>0{block([#strong(keylabel): #words.join("; ")])}
    }
  }
  let summary()=abstract()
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:descriptions(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})))<bv-art>])
      }else if not only{f}
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:descriptions(i,none)))<bv-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<bv-art>])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bv-source-footnote>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind)=context{
    let rows=query(<bv-art>).map(m=>m.value).filter(r=>r.kind==kind)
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
    let items=query(<bv-art>).map(m=>m.value).filter(r=>r.kind==image)
    if items.len()>0{
      heading(numbering:none)[Figure captions]
      for r in items{
        if r.n!=none{block([Fig. #r.n. #r.title])}else{block([Uncaptioned illustration in the separate contact sheet.])}
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
        if mode=="captions"{block([*Alt text:* #if r.alt.len()>0{r.alt.join("; ")}else{[Alternative description required.]}])}
      }
    }
  }
  let body()={summary();s("body");s("figures");s("tables");appendix()}
  let acknowledgment()=if named and present("acknowledgements"){
    heading(numbering:none,l("Acknowledgements","Remerciements","Danksagung"));s("acknowledgements");parbreak()
  }
  let statements()={
    if mode=="complete"{if named{heading(numbering:none)[Competing interests];if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[The author(s) declare none.]}}else{sec("Competing interests","conflicts-blind")}}else if not named{sec("Competing interests","conflicts-blind")}else if present("conflicts") or g("no_conflicts",d:false){heading(numbering:none,sl("Competing interests","Nasprotje interesov"));if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[The author(s) declare none.]}}
    sec(l("Ethics","Éthique","Ethik"),safe("ethics"))
    sec(l("Data availability","Disponibilité des données","Datenverfügbarkeit"),safe("data-availability"))
    sec(l("Author contributions","Contributions des auteurs","Autorenbeiträge"),safe("author-contributions"))
    sec(l("AI disclosure","Déclaration IA","KI-Erklärung"),safe("ai-use"))
  }
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,sl("References","Reference"))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:0pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  if mode=="figures"{capture(body(),only:true);replay(image);return}
  if mode=="tables"{capture(body(),only:true);replay(table);return}
  if mode=="captions"{capture(body(),only:true);legends();sec("Additional figure captions","figure-legends");return}
  if mode=="supplement"{heading[Supplementary material];set figure(numbering:"S1");s("supplement");s("supplementary");sec("Supplementary references","supplement-references");return}
  if mode=="title"{identity();abstract();return}
  if mode=="application"{if named{heading(numbering:none,sl("Application details","Podatki za prijavo"));title();identity();contacts();s("application-details")};return}
  title();identity()
  if mode=="cover"{contacts();heading[Cover letter];s(safe("cover-letter"));return}
  let core()={summary();counter(heading).update(0);if present("abbreviations"){block([Abbreviations#footnote(s("abbreviations"))])};s("body");s("figures");s("tables");acknowledgment();statements();sec(sl("Additional notes","Dodatne opombe"),"notes");appendix();if mode=="complete"{contacts();if named{sec(sl("Application details","Podatki za prijavo"),"application-details")}}}
  core()
  refs()
  sec(l("Additional figure captions","Légendes supplémentaires","Weitere Abbildungslegenden"),"figure-legends")
  sec(l("Additional table notes","Notes de tableau supplémentaires","Weitere Tabellenhinweise"),"table-legends")
  sec(l("Supplementary note","Note supplémentaire","Ergänzende Anmerkung"),"supplementary-note")
  if named{sec("Permissions","permissions")}
  if mode=="complete"{if present("supplement") or present("supplementary") or present("supplement-references"){heading[Supplementary material];s("supplement");s("supplementary");sec("Supplementary references","supplement-references")};if present(safe("cover-letter")){pagebreak(weak:true);heading(l("Cover letter","Lettre de présentation","Begleitschreiben"));s(safe("cover-letter"))}}
  else{if named and present("application-details"){block(sl("Application details are supplied separately in the official form.","Podatki za prijavo so navedeni v uradnem obrazcu."))};if present("supplement") or present("supplementary") or present("supplement-references"){block(l("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément.","Ergänzungsmaterial wird separat eingereicht."))};if present(safe("cover-letter")){block(l("Cover letter is supplied separately.","La lettre de présentation est fournie séparément.","Das Begleitschreiben wird separat eingereicht."))}}
}
