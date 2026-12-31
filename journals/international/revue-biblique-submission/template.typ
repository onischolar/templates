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
  let hr(en,local)=if meta.lang_code=="fr"{local}else{en}
  let l(en,fr,de)=if meta.lang_code=="fr"{("Acknowledgements":"Remerciements","Ethics":"Éthique","Data availability":"Disponibilité des données","Author contributions":"Contributions des auteurs","AI disclosure":"Déclaration IA","Supplementary material is supplied separately.":"Le matériel supplémentaire est fourni séparément.","Cover letter is supplied separately.":"La lettre de présentation est fournie séparément.").at(en,default:en)}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=1.8pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:"1.1.",supplement:hr("Section","Section"))
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(weight:"regular")
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:2):set block(above:12pt,below:12pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set block(above:12pt,below:12pt)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:hr("Figure","Figure"))
  show figure.where(kind:table):set figure(supplement:hr("Table","Tableau"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:l("Description not supplied.","Description non fournie.","Beschreibung fehlt."))
  set table(inset:4pt,align:left+top)
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
  set footnote.entry(gap:1.5pt,indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context if not query(<rb-source-footnote>).any(m=>m.value==e.note.location()){e}
  show figure.where(kind:"algorithm"):set par(spacing:8.7pt)
  show figure.where(kind:"algorithm"):set block(above:8.7pt,below:8.7pt)
  show raw.where(block:true):set block(above:8.7pt,below:8.7pt)
  set math.equation(numbering:"(1)")
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set block(above:12pt,below:12pt)
  let sec(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:lead,align(center,{set par(first-line-indent:0pt);text(weight:"regular",size:12pt,upper(meta.title));}))
  let author-name(a)={
    let declared=a.at("family",default:a.at("last_name",default:a.at("surname",default:"")))
    let words=a.name.split(" ")
    if has(declared) and a.name.ends-with(declared){[ #a.name.slice(0,a.name.len()-declared.len())#smallcaps(declared)]}
    else if words.len()>1{
      let suffix=if words.last().contains(".") and words.len()>2{words.last()}else{none}
      let family=if suffix==none{words.last()}else{words.at(-2)}
      let n=words.len()-if suffix==none{1}else{2}
      [#words.slice(0,n).join(" ") #smallcaps(family)#if suffix!=none{[ #suffix]}]
    }else{smallcaps(a.name)}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if people.len()>0{block(width:100%,align(center,smallcaps(if meta.lang_code=="fr"{[par]}else{[by]})))}
    for a in people{
      block(width:100%,align(center,author-name(a)))
      for u in a.affiliation_list.map(v=>v.name).filter(has).dedup(){block(width:100%,align(center,u))}
      for v in (a.at("department",default:""),a.at("address",default:""),a.at("location",default:""),a.at("email",default:""),a.at("orcid",default:"")).filter(has).dedup(){block(width:100%,align(center,v))}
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
    sec("Contact details","contact-details");sec("Author note","author-note")
  }
  let abstract()={
    for code in ("fr","en"){
      let native=meta.lang_code==code
      let contents=(if native{s("abstract")}else{none},s("abstract-"+code)).filter(has).dedup()
      let tt=g("title_"+code)
      if contents.len()>0 or has(tt){
        set text(lang:code)
        block(above:6pt,below:6pt,smallcaps(if code=="fr"{[Résumé]}else{[Abstract]}))
        if has(tt) and tt!=meta.title{block(tt)}
        for c in contents{block(c)}
      }
    }
    if meta.lang_code not in ("fr","en") and present("abstract"){block(s("abstract"))}
    if meta.keywords_list.len()>0{block([#hr("Keywords","Mots-clés"): #meta.keywords_list.join(", ")])}
    if meta.keywords_en_list.len()>0{block([Keywords: #meta.keywords_en_list.join(", ")])}
    if has(g("keywords_fr")){block([Mots-clés: #g("keywords_fr")])}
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
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:descriptions(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})))<rb-art>])
      }else if not only{f}
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:descriptions(i,none)))<rb-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<rb-art>])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rb-source-footnote>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind)=context{
    let rows=query(<rb-art>).map(m=>m.value).filter(r=>r.kind==kind)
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
    let items=query(<rb-art>).map(m=>m.value).filter(r=>r.kind==image)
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
    if mode=="title" or mode=="complete"{if named{heading(numbering:none)[Competing interests];if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[The author(s) declare none.]}}else{sec("Competing interests","conflicts-blind")}}else if not named{sec("Competing interests","conflicts-blind")}else if present("conflicts") or g("no_conflicts",d:false){heading(numbering:none)[Competing interests];if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[The author(s) declare none.]}}
    sec(l("Ethics","Éthique","Ethik"),safe("ethics"))
    sec(l("Data availability","Disponibilité des données","Datenverfügbarkeit"),safe("data-availability"))
    sec(l("Author contributions","Contributions des auteurs","Autorenbeiträge"),safe("author-contributions"))
    sec(l("AI disclosure","Déclaration IA","KI-Erklärung"),safe("ai-use"))
  }
  let refs()={sec(hr("Manuscript sources","Sources manuscrites"),"manuscript-sources");
    if present("bibliography") or present("bib_manual") or present("archival-sources") or present("newspaper-sources") or present("internet-sources"){
      heading(numbering:none,hr("Sources and literature","Bibliographie"))
      sec(hr("Sources","Sources"),"archival-sources");sec(hr("Newspapers","Presse"),"newspaper-sources");sec(hr("Internet sources","Sources en ligne"),"internet-sources");if present("bibliography") or present("bib_manual"){heading(level:2,numbering:none,hr("Literature","Études"))}
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  if mode=="figures"{capture(body(),only:true);replay(image);return}
  if mode=="tables"{capture(body(),only:true);replay(table);return}
  if mode=="captions"{capture(body(),only:true);legends();sec("Additional figure captions","figure-legends");return}
  if mode=="supplement"{heading[Supplementary material];set figure(numbering:"S1");s("supplement");s("supplementary");sec("Supplementary references","supplement-references");return}
  title();identity()
  if mode=="title"{contacts();sec(hr("Author biography","Biographie"),"biography");statements();sec("Permissions","permissions");return}
  if mode=="cover"{contacts();heading[Cover letter];s(safe("cover-letter"));return}
  let core()={abstract();if present("abbreviations"){block([Abbreviations#footnote(s("abbreviations"))])};s("body");s("figures");s("tables");acknowledgment();statements();sec(l("Additional notes","Notes supplémentaires","Weitere Anmerkungen"),"notes");appendix();if mode=="complete"{sec("Contact details","contact-details");sec("Author note","author-note")}}
  core()
  if mode=="complete" or (has(g("style")) and g("style") not in ("https://cdn.jsdelivr.net/gh/onischolar/templates@main/journals/international/revue-biblique-submission/citation.csl","https://onischolar.com/styles/revue-biblique-submission","revue-biblique-submission")){refs()}else if present("bib_manual"){heading(numbering:none,hr("References","Bibliographie"));s("bib_manual")}
  if named{sec(hr("Author biography","Biographie"),"biography")}
  sec(l("Additional figure captions","Légendes supplémentaires","Weitere Abbildungslegenden"),"figure-legends")
  sec(l("Additional table notes","Notes de tableau supplémentaires","Weitere Tabellenhinweise"),"table-legends")
  sec(l("Supplementary note","Note supplémentaire","Ergänzende Anmerkung"),"supplementary-note")
  if named{sec("Permissions","permissions")}
  if mode=="complete"{if present("supplement") or present("supplementary") or present("supplement-references"){heading[Supplementary material];s("supplement");s("supplementary");sec("Supplementary references","supplement-references")};if present(safe("cover-letter")){pagebreak(weak:true);heading(l("Cover letter","Lettre de présentation","Begleitschreiben"));s(safe("cover-letter"))}}
  else{if present("supplement") or present("supplementary") or present("supplement-references"){block(l("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément.","Ergänzungsmaterial wird separat eingereicht."))};if present(safe("cover-letter")){block(l("Cover letter is supplied separately.","La lettre de présentation est fournie séparément.","Das Begleitschreiben wird separat eingereicht."))}}
}
