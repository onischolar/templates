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
  let sr(en,local)=if meta.lang_code=="sr"{local}else{en}
  let people=if named{meta.authors}else{()}
  let l(en,fr,de)=if meta.lang_code=="fr"{fr}else if meta.lang_code=="de"{de}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=8.7pt
  set par(first-line-indent:0pt,leading:lead,spacing:8.7pt,justify:false)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):h=>align(center,smallcaps(h.body))
  show heading.where(level:2):h=>align(center,emph(h.body))
  show heading.where(level:2):set block(below:0pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set block(below:0pt)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:sr("Figure","Слика"))
  show figure.where(kind:table):set figure(supplement:sr("Table","Табела"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:l("Description not supplied.","Description non fournie.","Beschreibung fehlt."))
  set table(inset:4pt,align:left+top)
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:0pt,first-line-indent:0pt)
  set footnote.entry(gap:lead,indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context if not query(<muz-source-footnote>).any(m=>m.value==e.note.location()){e}
  set math.equation(numbering:"(1)")
  show quote.where(block:true):set text(size:12pt)
  let sec(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:lead,align(center,{
    set par(first-line-indent:0pt)
    let native=if meta.lang_code=="sr"{"sr"}else{"en"}
    let titles=("en","sr").map(code=>(if native==code{meta.title}else{none},g("title_"+code)).filter(has).dedup().map(value=>(code:code,value:value))).flatten()
    let n=(s(if named{"project-note"}else{"project-note-blind"}),s(if named{"funding"}else{"funding-blind"})).filter(has).dedup()
    for (i,item) in titles.enumerate(){block({text(size:16pt,lang:item.code,smallcaps(item.value));if i==titles.len()-1 and n.len()>0 and mode not in ("title","cover"){footnote(numbering:n=>"*",n.join(parbreak()));counter(footnote).update(0)}})}
  }))
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    heading(numbering:none)[Author information]
    for a in people{
      block(a.name)
      for u in a.affiliation_list.map(v=>v.name).filter(has).dedup(){block(u)}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    sec("Подаци о аутору","author-information-sr")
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
    let native=if meta.lang_code=="sr"{"sr"}else{"en"}
    for (code,label,keylabel) in (("en","Abstract","Keywords"),("sr","Апстракт","Кључне речи")){
      let chunks=(if code==native{s("abstract")}else{none},s("abstract-"+code)).filter(has).dedup()
      if chunks.len()>0{{set text(lang:code);heading(numbering:none,label);chunks.join(parbreak())}}
      let words=(if code==native and meta.keywords_list.len()>0{meta.keywords_list.join(", ")}else{none},g("keywords_"+code)).filter(has).dedup()
      if words.len()>0{block([#keylabel: #words.join("; ")])}
    }
  }
  let summary()={
    let order=if meta.lang_code=="sr"{("en","sr")}else{("sr","en")}
    for code in order{
      let key="summary-"+code
      if present(key){{set text(lang:code);align(center,smallcaps([#if named{people.map(a=>a.name).join(", ");linebreak()} #if has(g("title_"+code)){g("title_"+code)}else{meta.title} (#if code=="sr"{[Резиме]}else{[Summary]})]));s(key)}}
    }
  }
  let has-summary=present("summary-en") or present("summary-sr")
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:descriptions(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})))<muz-art>])
        if not only{pdf.artifact(block(align(center,[#if f.kind==image{sr("Figure","Слика")}else{sr("Table","Табела")} #if n!=none{n} #sr("here","овде")])))}
      }else if not only{f}
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:descriptions(i,none)))<muz-art>]);if not only{pdf.artifact(block(sr("Illustration supplied separately.","Илустрација је приложена засебно.")))}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<muz-art>]);if not only{pdf.artifact(block(sr("Table supplied separately.","Табела је приложена засебно.")))}}
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<muz-source-footnote>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind)=context{
    let rows=query(<muz-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if i==0 and mode=="manuscript"{pagebreak(weak:true)}
      set par.line(numbering:none)
      if kind==table{
        if r.n!=none{block(sticky:true,[#sr("Table","Табела") #r.n. #r.title])}
        r.body
      }else{
        if i>0{pagebreak(weak:true)}
        if r.n!=none{block([#sr("Figure","Слика") #r.n])}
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
    let items=query(<muz-art>).map(m=>m.value).filter(r=>r.kind==image)
    if items.len()>0{
      heading(numbering:none)[Figure captions]
      for r in items{
        if r.n!=none{block([#sr("Figure","Слика") #r.n. #r.title])}else{block([Uncaptioned illustration supplied separately.])}
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
        if mode=="captions"{block([*Alt text:* #if r.alt.len()>0{r.alt.join("; ")}else{[Alternative description required.]}])}
      }
    }
  }
  let table-list()=context{
    let items=query(<muz-art>).map(m=>m.value).filter(r=>r.kind==table)
    if items.len()>0{heading(numbering:none)[Table captions];for r in items{if r.n!=none{block([#sr("Table","Табела") #r.n. #r.title])}else{block([Uncaptioned table supplied in the separate figures and tables file.])};if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}}}
  }
  let body()={s("abstract");s("abstract-en");s("abstract-sr");s("summary-en");s("summary-sr");s("body");s("figures");s("tables");s("musical-examples");appendix()}
  let acknowledgment()=if named and (present("acknowledgements") or present("funding")){
    heading(numbering:none,l("Acknowledgements","Remerciements","Danksagung"));s("acknowledgements");parbreak()
  }
  let statements()={
    if named{if present("conflicts") or g("no_conflicts",d:false){heading(numbering:none,sr("Competing interests","Сукоб интереса"));if present("conflicts"){s("conflicts")}else{[The author(s) declare none.]}}}
    else{sec(sr("Competing interests","Сукоб интереса"),"conflicts-blind")}
    sec(sr("Ethics","Етика"),safe("ethics"))
    sec(sr("Data availability","Доступност података"),safe("data-availability"))
  }
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,sr("List of references","Листа референци"))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  if mode=="artwork"{capture(body(),only:true);replay(table);pagebreak(weak:true);replay(image);return}
  if mode=="figures"{capture(body(),only:true);replay(image);return}
  if mode=="tables"{capture(body(),only:true);replay(table);return}
  if mode=="captions"{capture(body(),only:true);legends();sec("Additional figure captions","figure-legends");return}
  if mode=="supplement"{heading[Supplementary material];set figure(numbering:"S1");s("supplement");s("supplementary");sec("Supplementary references","supplement-references");return}
  if mode=="abstract"{title();abstract();return}
  if mode=="summary"{summary();return}
  if mode=="title"{if named{identity();contacts();statements();sec("Permissions","permissions")};return}
  if mode=="cover"{if named{identity();contacts()};sec("Cover letter",safe("cover-letter"));return}
  if named{identity();pagebreak(weak:true)}
  title();abstract()
  if has-summary{pagebreak(weak:true);summary()}
  pagebreak(weak:true)
  let core()={s("body");s("figures");s("tables");s("musical-examples");if named{sec(sr("Acknowledgements","Захвалница"),"acknowledgements");sec(sr("Author contributions","Допринос аутора"),"author-contributions");sec(sr("AI disclosure","Изјава о вештачкој интелигенцији"),"ai-use")}else{sec(sr("Author contributions","Допринос аутора"),"author-contributions-blind");sec(sr("AI disclosure","Изјава о вештачкој интелигенцији"),"ai-use-blind")};statements();sec(sr("Additional notes","Додатне напомене"),"notes");appendix()}
  if mode=="complete"{core()}else{capture(core())}
  sec(sr("Archival sources","Архивски извори"),"archival-sources")
  refs()
  sec(sr("Discography","Дискографија"),"discography")
  if mode=="manuscript"{legends();table-list()}
  sec(sr("List of examples","Списак примера"),"examples-list")
  sec(l("Additional figure captions","Légendes supplémentaires","Weitere Abbildungslegenden"),"figure-legends")
  sec(l("Additional table notes","Notes de tableau supplémentaires","Weitere Tabellenhinweise"),"table-legends")
  sec(l("Supplementary note","Note supplémentaire","Ergänzende Anmerkung"),"supplementary-note")
  if named{sec("Permissions","permissions")}
  if mode=="complete"{if present("supplement") or present("supplementary") or present("supplement-references"){heading[Supplementary material];s("supplement");s("supplementary");sec("Supplementary references","supplement-references")};if present(safe("cover-letter")){pagebreak(weak:true);sec(l("Cover letter","Lettre de présentation","Begleitschreiben"),safe("cover-letter"))}}
  else{if present("supplement") or present("supplementary") or present("supplement-references"){block(l("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément.","Ergänzungsmaterial wird separat eingereicht."))};if present(safe("cover-letter")){block([Cover letter and response to reviewers are supplied separately.])}}
}
