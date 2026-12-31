#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","revision","complete","title","cover")
  let people=if named{meta.authors}else{()}
  let hr(en,local)=if meta.lang_code=="fr"{local}else{en}
  let l(en,fr,de)=if meta.lang_code=="fr"{("Acknowledgements":"Remerciements","Ethics":"Éthique","Data availability":"Disponibilité des données","Author contributions":"Contributions des auteurs","AI disclosure":"Déclaration IA","Supplementary material is supplied separately.":"Le matériel supplémentaire est fourni séparément.","Cover letter is supplied separately.":"La lettre de présentation est fournie séparément.").at(en,default:en)}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none,supplement:[Section])
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")

  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set block(above:12pt,below:12pt)
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:3):set block(above:12pt,below:12pt)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:hr("Figure","Figure"))
  show figure.where(kind:table):set figure(supplement:hr("Table","Tableau"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:l("Description not supplied.","Description non fournie.","Beschreibung fehlt."))
  set table(inset:4pt,align:left+top,stroke:(x:none,y:none))
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set footnote.entry(gap:1.5pt,indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context if not query(<jole-source-footnote>).any(m=>m.value==e.note.location()){e}
  show figure.where(kind:"algorithm"):set par(spacing:8.7pt)
  show figure.where(kind:"algorithm"):set block(above:8.7pt,below:8.7pt)
  show raw.where(block:true):set block(above:8.7pt,below:8.7pt)
  set math.equation(numbering:"(1)")
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set block(above:12pt,below:12pt)
  let sec(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:lead,align(center,{set par(first-line-indent:0pt);text(weight:"bold",size:14pt,meta.title);}))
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

    for a in people{
      block(width:100%,align(center,a.name))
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
  let abstract()={sec("Abstract","abstract");if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}}
  let counts()={if has(g("word_count")){block([Word count including footnotes: #g("word_count")])}}
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  let alts(x)={
    if x==none{return ()}
    if x.func()==image{return (x.at("alt",default:none),)}
    let c=x.at("children",default:());if x.has("body"){c.push(x.body)};c.map(alts).flatten()
  }
  let descriptions(x,t)=alts(x).filter(a=>has(a) and a!=number-text(t) and a!="Description not supplied.").dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()>0{values.join("; ")}else{[Add a distinct description of this figure before submission.]}]))
  show: oni-figures.with(layout:p=>if p.kind==image{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(descriptions(p.body,p.title))
    if p.note!=none{block(p.note)}
    if p.footnotes!=none{p.footnotes}
  }else{oni-figure-layout(p)})
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Illustration")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind==image or (only and f.kind==table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:descriptions(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})))<jole-art>])
        if not only{block(width:100%,[Figure #n supplied separately.]);if f.caption!=none{block([Figure #n. #if p==none{f.caption.body}else{p.title}])};alt-line(descriptions(if p==none{f.body}else{p.body},if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}));if p!=none{if p.note!=none{block(p.note)};if p.footnotes!=none{p.footnotes}}}
      }else if not only{f}
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,alt:descriptions(i,none)))<jole-art>#if not only{block([Uncaptioned illustration supplied separately.]);alt-line(descriptions(i,none))}])
    }
    if only{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<jole-art>])
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jole-source-footnote>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind)=context{
    let rows=query(<jole-art>).map(m=>m.value).filter(r=>r.kind==kind)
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
    let items=query(<jole-art>).map(m=>m.value).filter(r=>r.kind==image)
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
  let data-statement()={heading(numbering:none)[Data availability];if present(safe("data-availability")){s(safe("data-availability"));parbreak()}}
  let statements()={
    if mode=="title" or mode=="complete"{if named{heading(numbering:none)[Competing interests];if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[The author(s) declare none.]}}else{sec("Competing interests","conflicts-blind")}}else if not named{sec("Competing interests","conflicts-blind")}else if present("conflicts") or g("no_conflicts",d:false){heading(numbering:none)[Competing interests];if present("conflicts"){s("conflicts")}else if g("no_conflicts",d:false){[The author(s) declare none.]}}
    sec(l("Ethics","Éthique","Ethik"),safe("ethics"))

    sec(l("Author contributions","Contributions des auteurs","Autorenbeiträge"),safe("author-contributions"))
    sec(l("AI disclosure","Déclaration IA","KI-Erklärung"),safe("ai-use"))
  }
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[References]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  if mode=="figures"{capture(body(),only:true);replay(image);return}
  if mode=="tables"{capture(body(),only:true);replay(table);return}
  if mode=="captions"{capture(body(),only:true);legends();sec("Additional figure captions","figure-legends");return}
  if mode=="supplement"{heading[Supplementary material];set figure(numbering:"S1");s("supplement");s("supplementary");sec("Supplementary references","supplement-references");sec("Video supplement","video-supplement");return}
  title();identity();counts()
  if named and mode!="title" and mode!="cover"{
    let a=people.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if a==none{a=people.find(a=>has(a.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name; #a.email#if has(a.at("address",default:"")){[; #a.address]}])}
  }
  if mode=="title"{contacts();sec("Author biography","biography");sec("Permissions","permissions");return}
  if mode=="cover"{contacts();heading[Cover letter];s(safe("cover-letter"));return}
  let core()={abstract();sec("Abbreviations","abbreviations");if mode=="revision"{capture({s("body");s("figures");s("tables")})}else{s("body");s("figures");s("tables")};if named{acknowledgment()};data-statement();statements();sec(l("Additional notes","Notes supplémentaires","Weitere Anmerkungen"),"notes");if mode=="revision"{capture(appendix())}else{appendix()};if mode=="complete"{sec("Contact details","contact-details");sec("Author note","author-note")}}
  core()
  refs()
  if named and mode=="complete"{sec("Author biography","biography")}
  sec("Video legends","video-legends")
  sec(l("Additional figure captions","Légendes supplémentaires","Weitere Abbildungslegenden"),"figure-legends")
  sec(l("Additional table notes","Notes de tableau supplémentaires","Weitere Tabellenhinweise"),"table-legends")
  sec(l("Supplementary note","Note supplémentaire","Ergänzende Anmerkung"),"supplementary-note")
  if named{sec("Permissions","permissions")}
  if mode=="complete"{if present("supplement") or present("supplementary") or present("supplement-references") or present("video-supplement"){heading[Supplementary material];s("supplement");s("supplementary");sec("Supplementary references","supplement-references");sec("Video supplement","video-supplement")};if present(safe("cover-letter")){pagebreak(weak:true);heading(l("Cover letter","Lettre de présentation","Begleitschreiben"));s(safe("cover-letter"))}}
  else{if present("supplement") or present("supplementary") or present("supplement-references") or present("video-supplement"){block(l("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément.","Ergänzungsmaterial wird separat eingereicht."))};if present(safe("cover-letter")){block(l("Cover letter is supplied separately.","La lettre de présentation est fournie séparément.","Das Begleitschreiben wird separat eingereicht."))}}
}
