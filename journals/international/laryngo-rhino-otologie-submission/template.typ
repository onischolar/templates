#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","sponsor-role","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let en=g("manuscript_language",d:"de")=="en"
  let tr(de,en-text)=if en{en-text}else{de}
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
        block(width:100%,[#if x in c{[#tr([Korrespondenz: ],[Corresponding author: ])]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if has(g("title_en")){block(width:100%,text(lang:"en",weight:"bold",g("title_en")))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ #tr([Aktuelle Adresse:],[Present address:]) #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:if en{"en"}else{"de"},region:if en{"US"}else{"DE"})
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Abb.],[Fig.]))
  show figure.where(kind:table):set figure(supplement:tr([Tab.],[Table]))
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #tr([wird gesondert eingereicht.],[is supplied separately.])])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:tr([Tab.],[Table]),body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block(tr([Tabelle wird gesondert eingereicht.],[Table is supplied separately.]))}])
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
    set par(leading:15.6pt,spacing:15.6pt)
    show table.cell:set par(leading:15.6pt,spacing:15.6pt)
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let signs=("†","‡","§","¶")
          let mark=signs.at(calc.rem(n - 1,signs.len())) * calc.ceil(n/signs.len())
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
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,{set par(leading:15.6pt,spacing:15.6pt);caption})}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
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
            set heading(supplement:tr([Anhang],[Appendix]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([#tr([Anhang],[Appendix]) #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,tr([Anhang],[Appendix]))}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let title-line()={if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",meta.title))};if has(g("title_en")){block(width:100%,text(lang:"en",weight:"bold",g("title_en")))}}
  let article=g("article_type",d:"original")
  let title-page()=if meta.is_blind{title-line()}else{author-front()}
  let abstracts()={
    let a=(("abstract-background",[Hintergrund]),("abstract-methods",[Material und Methoden]),("abstract-results",[Ergebnisse]),("abstract-conclusions",[Schlussfolgerungen]))
    let b=(("abstract-en-objective",[Objective]),("abstract-en-methods",[Material and Methods]),("abstract-en-results",[Results]),("abstract-en-conclusions",[Conclusions]))
    if has(s("abstract")) or a.any(x=>has(s(x.first()))){
      heading(numbering:none,[Zusammenfassung])
      s("abstract")
      for (k,l) in a{if has(s(k)){block([*#l:* #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([*Schlüsselwörter:* #meta.keywords_list.join(", ")])}
    {
      set text(lang:"en")
      if has(s("abstract-en")) or b.any(x=>has(s(x.first()))){
        heading(numbering:none,[Abstract])
        s("abstract-en")
        for (k,l) in b{if has(s(k)){block([*#l:* #s(k)])}}
      }
      if has(g("keywords_en")){block([*Keywords:* #g("keywords_en")])}
    }
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extras(level:2)={
      for (k,l) in (("ethics-statement",tr([Ethik],[Ethics approval])),("consent-participate",tr([Einwilligung zur Teilnahme],[Consent to participate])),("consent-publication",tr([Einwilligung zur Veröffentlichung],[Consent for publication]))){if has(s(k)){heading(numbering:none,level:level,l);s(k)}}
    }
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{extras();done=true};method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Methodology],[Material und Methoden],[Methoden])};e}
    if not done{extras(level:1)}
  }
  let case-card=false
  if part=="title-page"{title-page();return}
  if part=="abstract-file"{abstracts();return}
  if part=="ack-file"{if not meta.is_blind{sec("acknowledgements",tr([Danksagung],[Acknowledgments]))};return}
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",tr([Anschreiben],[Cover letter]))};return}
  if part=="appendix"{title-line();render-appendix();return}
  if part in ("figures","tables","captions","supplement"){
    source-art({manuscript-body();s("tables");s("figures")})
    if part=="supplement"{
      title-line()
      sec("supplementary",tr([Zusatzmaterial],[Supporting information]))
      sec("supplementary-caption",tr([Legenden zum Zusatzmaterial],[Supporting information legends]))
      sec("reporting-checklist",tr([Checkliste],[Reporting checklist]))
      bib(tr([Literatur],[References]),12pt,15.6pt)
    }else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  title-page()
  if has(s("body")){pagebreak(weak:true)}
  if part=="preview"{abstracts()}
  else if has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0 or has(g("keywords_en")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions","abstract-en-objective","abstract-en-methods","abstract-en-results","abstract-en-conclusions").any(k=>has(s(k))){
    if case-card{block(tr([Zusammenfassung und Schlüsselwörter sind für Kasuistiken nicht vorgesehen; sie bleiben in der vollständigen Ansicht erhalten.],[Abstract and keywords are not accepted for this case report; they remain in the complete proof.]))}
    else{block(tr([Zusammenfassung und Schlüsselwörter werden separat eingereicht.],[Abstract and keywords are submitted separately.]))}
  }
  source-art({manuscript-body();s("tables");s("figures")},main:true)
  sec("author-contributions",tr([Autorenbeiträge],[Author contributions]))
  sec("data-availability",tr([Datenverfügbarkeit],[Data availability]))
  sec("funding",tr([Finanzierung],[Funding]))
  sec("ai-declaration",tr([KI-Einsatz],[AI disclosure]))
  if has(s("body")) or has(s("competing-interests")){
    heading(numbering:none,tr([Interessenkonflikt],[Conflict of interest]))
    if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{tr([Es besteht kein Interessenkonflikt.],[The authors declare no conflicts of interest.])}
  }
  if not case-card or part=="preview"{bib(tr([Literatur],[References]),12pt,15.6pt)}
  else if has(s("bib_manual")){block(tr([Manuelle Literaturangaben sind in der vollständigen Ansicht erhalten; Kasuistiken verwenden Kurzreferenzen im Text.],[Manual references remain in the complete proof; case reports use inline short references.]))}
  context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
    heading(numbering:none,tr([Abbildungslegenden],[Figure legends]))
    separate-art(image,legends:true)
    s("figure-legends")
  }
  sec("video-legends",tr([Videolegenden],[Video legends]))
  sec("supplementary-caption",tr([Legenden zum Zusatzmaterial],[Supporting information legends]))
  if part=="preview"{
    separate-art(table,tail:true)
    separate-art(image,tail:true)
    render-appendix()
    sec("supplementary",tr([Zusatzmaterial],[Supporting information]))
    sec("reporting-checklist",tr([Checkliste],[Reporting checklist]))
    if not meta.is_blind{sec("acknowledgements",tr([Danksagung],[Acknowledgments]));sec("cover-letter",tr([Anschreiben],[Cover letter]))}
  }else{
    if not meta.is_blind and has(s("acknowledgements")){block(tr([Danksagungen werden separat eingereicht.],[Acknowledgments are submitted separately.]))}
    if has(s("appendix")){block(tr([Anhänge werden gesondert eingereicht.],[Appendices are supplied separately.]))}
    if has(s("supplementary")) or has(s("reporting-checklist")){block(tr([Zusatzmaterial und Checkliste werden separat eingereicht.],[Supporting information and checklist are supplied separately.]))}
    if not meta.is_blind and has(s("cover-letter")){block(tr([Das Anschreiben wird separat eingereicht.],[Cover letter is supplied separately.]))}
  }
}
