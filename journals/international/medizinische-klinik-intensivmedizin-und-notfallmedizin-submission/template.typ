#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","sponsor-role","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let c=a.filter(x=>x.at("corresponding",default:false))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[#[Korrespondenz: ]]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let title-line()={
    if has(meta.title){block(width:100%,below:6pt,text(weight:"bold",size:14pt,meta.title))}
    if has(g("subtitle")){block(width:100%,g("subtitle"))}
    if has(g("title_en")){block(width:100%,text(lang:"en",weight:"bold",g("title_en")))}
    if has(g("subtitle_en")){block(width:100%,text(lang:"en",g("subtitle_en")))}
  }
  let author-front()={
    title-line()
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ #[Aktuelle Adresse:] #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
    if not meta.is_blind and has(g("corresponding_phone")){block([Telefon: #g("corresponding_phone")])}
  }
  set page(paper:"a4",margin:(x:25mm,y:20mm),numbering:"1",number-align:top+right)
  set text(font:if g("article_type",d:"original")=="case"{("Calibri",)+latin-sans}else{latin-sans},size:11pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"de",region:"DE")
  set par(leading:9.15pt,spacing:10pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:14pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(size:11pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Abb.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.caption: set par(first-line-indent:0pt,leading:9.15pt,spacing:10pt,justify:false)
  show figure.caption: set text(size:11pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if main and f.kind==table{return f}
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
      if main{block(width:100%,[#f.supplement #if n!=none{n} #[wird gesondert eingereicht.]])}
    }
    show table:t=>if main{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Tab.],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])}
    if main{content
    }else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,{set par(leading:9.15pt,spacing:10pt);caption})}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
            set figure(numbering:n=>letter+"."+str(n))
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Anhang],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([#[Anhang] #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Anhang])}
            pieces.slice(start,stop).join()
          }
        }
  }
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let title-page()={
    if meta.is_blind{title-line()}else{
      heading(numbering:none,[Titelblatt])
      author-front()
      if has(s("author-portrait")){
        show figure:f=>f.body
        align(left,s("author-portrait"))
      }
    }
    if article=="case"{
      if has(s("competing-interests")){sec("competing-interests",[Interessenkonflikt])}else if not meta.is_blind and g("conflict_status")=="none"{block([*Interessenkonflikt:* Es besteht kein Interessenkonflikt.])}
      sec("ethics-statement",[Einhaltung ethischer Richtlinien])
    }
  }
  let abstracts()={
    let a=(("abstract-background",[Hintergrund]),("abstract-objective",[Ziel der Arbeit]),("abstract-methods",[Material und Methoden]),("abstract-results",[Ergebnisse]),("abstract-conclusions",[Diskussion]))
    let b=(("abstract-en-background",[Background]),("abstract-en-objective",[Objectives]),("abstract-en-methods",[Materials and methods]),("abstract-en-results",[Results]),("abstract-en-conclusions",[Conclusions]))
    if article!="case" or part=="preview"{
      if has(s("abstract")) or a.any(x=>has(s(x.first()))){
        heading(numbering:none,[Zusammenfassung])
        s("abstract")
        for (k,l) in a{if has(s(k)){block([*#l:* #s(k)])}}
      }
      {
        set text(lang:"en")
        if has(s("abstract-en")) or b.any(x=>has(s(x.first()))){
          heading(numbering:none,[Abstract])
          s("abstract-en")
          for (k,l) in b{if has(s(k)){block([*#l:* #s(k)])}}
        }
      }
    }else if has(s("abstract")) or has(s("abstract-en")) or (a+b).any(x=>has(s(x.first()))){block([Für Bild und Fall ist keine Zusammenfassung vorgesehen; diese bleibt in der vollständigen Ansicht erhalten.])}
    if meta.keywords_list.len()>0{block([*Schlüsselwörter:* #meta.keywords_list.join(", ")])}
    if has(g("keywords_en")){block([*Keywords:* #g("keywords_en")])}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extras(level:2)={
      for (k,l) in (("ethics-statement",[Ethik]),("consent-participate",[Einwilligung zur Teilnahme]),("consent-publication",[Einwilligung zur Veröffentlichung]),("ai-declaration",[KI-Einsatz])){if has(s(k)) and (k!="ethics-statement" or article!="case" or meta.is_blind){heading(numbering:none,level:level,l);s(k)}}
    }
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{extras();done=true};method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Methodology],[Material und Methoden],[Methoden])};e}
    if not done{extras(level:1)}
  }
  if part=="graphical-abstract"{set page(width:16cm,height:auto,margin:5mm,numbering:none);show figure:f=>f.body;s("graphical-abstract");return}
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Anschreiben])};return}
  if part=="appendix"{title-line();render-appendix();return}
  if part in ("figures","tables","captions","supplement"){
    source-art({manuscript-body();s("tables");s("figures")})
    if part=="supplement"{
      title-line()
      sec("supplementary",[Zusatzmaterial])
      sec("supplementary-caption",[Legenden zum Zusatzmaterial])
      sec("reporting-checklist",[Checkliste])
      bib([Literatur],11pt,9.15pt)
    }else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  if meta.is_blind{title-line()}else{title-page();if has(s("body")){pagebreak(weak:true)}}
  counter(figure.where(kind:image)).update(0)
  abstracts()
  sec("lead-in",[Hinführung zum Thema])
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  sec("practical-conclusion",[Fazit für die Praxis])
  sec("author-contributions",[Autorenbeiträge])
  sec("data-availability",[Datenverfügbarkeit])
  sec("funding",[Finanzierung])
  if not meta.is_blind{sec("acknowledgements",[Danksagung])}
  if article!="case" or meta.is_blind{
    if has(s("body")) or has(s("competing-interests")){
      heading(numbering:none,[Interessenkonflikt])
      if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{[Es besteht kein Interessenkonflikt.]}
    }
  }
  bib([Literatur],11pt,9.15pt)
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    heading(numbering:none,[Abbildungslegenden])
    separate-art(image,legends:true)
    s("figure-legends")
  }
  sec("video-legends",[Videolegenden])
  sec("supplementary-caption",[Legenden zum Zusatzmaterial])
  if part=="preview"{
    separate-art(image,tail:true)
    render-appendix()
    sec("supplementary",[Zusatzmaterial])
    sec("reporting-checklist",[Checkliste])
    sec("graphical-abstract",[Graphical Abstract])
    if not meta.is_blind{sec("cover-letter",[Anschreiben])}
  }else{
    if has(s("graphical-abstract")){block([Der Graphical Abstract wird separat eingereicht.])}
    if has(s("appendix")){block([Anhänge werden gesondert eingereicht.])}
    if has(s("supplementary")) or has(s("reporting-checklist")){block([Zusatzmaterial und Checkliste werden separat eingereicht.])}
    if not meta.is_blind and has(s("cover-letter")){block([Das Anschreiben wird separat eingereicht.])}
  }
}
