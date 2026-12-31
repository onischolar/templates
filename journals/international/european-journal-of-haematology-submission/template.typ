#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("reproduction-permission","sponsor-role","helsinki-statement","animal-ethics","reporting-guidelines","ethical-statement","data-availability","ethics-statement","competing-interests","consent-participate","consent-publication","funding","author-contributions","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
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
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    let ca=a.filter(x=>x.at("corresponding",default:false))
    let c=ca.slice(0,calc.min(1,ca.len()))
    if c.len()==0{let e=a.filter(x=>has(x.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for x in c{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x in c{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    for x in a.filter(x=>has(x.at("orcid",default:""))){block([#x.name: #x.orcid])}
    if equal.len()>0{block([Equal contribution: #equal.map(x=>x.name).join(" and ") contributed equally to this work.])}
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(lang:"en",region:"US",font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  let revision=g("phase",d:"initial")=="revision"
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  let source-art(content, main:false, eaddenda:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[is supplied separately.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table is supplied separately.])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<ejh-endnote>).any(m=>m.value.loc==f.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=("†","‡","§","¶").at(calc.rem(n - 1,4))* (calc.floor((n - 1)/4)+1)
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
      let caption=if x.n!=none or x.title!=none{if kind==image{strong([#x.supplement #x.n #if x.title!=none{x.title}])}else{[#x.supplement #x.n #if x.title!=none{x.title}]}}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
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
            counter(math.equation).update(0)
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  set footnote.entry(separator:none)
  let ec=counter("ejh-endnotes")
  show footnote:f=>{ec.step();context{let mark=str(ec.get().first());[#super(mark)#pdf.artifact([#metadata((loc:f.location(),mark:mark,body:f.body))<ejh-endnote>])]}}
  let endnotes()=context{
    let items=query(<ejh-endnote>)
    if items.len()>0{heading(numbering:none,[Endnotes]);for item in items{block([#super(item.value.mark) #item.value.body])}}
  }
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
  let title-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if g("article_type",d:"original")!="original"{block((review:[Review],case:[Case report],letter:[Letter]).at(g("article_type"),default:[]))}
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if not meta.is_blind{
      if has(g("phone")){block([Telephone: #g("phone")])}
      if has(g("fax")){block([Fax: #g("fax")])}
    }
    for (k,label) in (("abstract_word_count","Abstract word count"),("word_count","Manuscript word count"),("reference_count","Number of references"),("figure_count","Number of figures"),("table_count","Number of tables"),("supplement_count","Number of supplemental illustrations and tables")){
      if has(g(k)){block([#label: #g(k)])}
    }
    if ("novelty-new","novelty-finding","novelty-relevance").any(k=>has(s(k))){
      heading(numbering:none,[Novelty Statement])
      for (k,label) in (("novelty-new",[New aspect]),("novelty-finding",[Central finding]),("novelty-relevance",[Specific clinical relevance])){
        if has(s(k)){block([#strong(label): #s(k)])}
      }
    }
  }
  let extras()={
    if meta.is_blind and has(s("ethics-statement")){parbreak();block([*Ethical approval:* #s("ethics-statement")])}
    if meta.is_blind and has(s("consent-participate")){block([*Informed consent:* #s("consent-participate")])}
    if has(s("helsinki-statement")){block([*Declaration of Helsinki:* #s("helsinki-statement")])}
    if has(s("animal-ethics")){block([*Animal research ethics:* #s("animal-ethics")])}
  }
  let manuscript-body()={
    set heading(numbering:none)
    s("body")
    extras()
  }
  let statements()={
    sec("data-availability",[Data availability statement])
    if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none,[Acknowledgments]);s("acknowledgements");parbreak();s("funding")}
    sec("competing-interests",[Conflict of interest]);sec("ethics-statement",[Ethics approval])
    sec("consent-participate",[Patient consent]);sec("reproduction-permission",[Permission to reproduce materials])
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    sec("consent-publication",[Consent to publish])
    sec("ai-declaration",[AI disclosure])
    sec("author-contributions",[Author contributions])
  }
  if part=="title-page"{title-page();statements();return}
  if part=="plain-summary"{
    block(width:100%,text(size:16pt,weight:"bold",[Plain Language Summary on #meta.title]))
    s("plain-summary")
    return
  }
  if part=="cover-letter"{title-line();if not meta.is_blind{sec("cover-letter",[Cover letter])};return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    if part!="supplement"{source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
    if part=="supplement"{render-appendix();sec("supplementary",[Supporting information]);bib([References],12pt,15.6pt);endnotes()}
    else{
      separate-art(if part=="tables"{table}else{image},legends:part=="captions")
      if part=="captions"{s("figure-legends")}
    }
    return
  }
  title-page()
  if not meta.is_blind{statements()}
  if has(s("abstract")) or ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
    pagebreak(weak:true)
    heading(numbering:none,[Abstract])
    s("abstract")
    if has(s("abstract-background")) or has(s("abstract-objective")){block([*Objectives:* #s("abstract-background") #s("abstract-objective")])}
    for (k,label) in (("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions])){
      if has(s(k)){block([#strong(label): #s(k)])}
    }
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
    s("abstract-registration");s("data-identifier")
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if has(s("body")) or has(s("figures")) or has(s("tables")){pagebreak(weak:true)}
  if revision{source-art({manuscript-body();s("tables");s("figures")},main:true)}else{manuscript-body();s("tables");s("figures")}
  if meta.is_blind{
    sec("funding",[Funding])
    sec("competing-interests",[Conflict of interest])
    sec("consent-publication",[Consent to publish])
    sec("data-availability",[Data availability])
    sec("author-contributions",[Author contributions])
    sec("ai-declaration",[AI disclosure])
    sec("reproduction-permission",[Permission to reproduce materials])
  }
  sec("sponsor-role",[Role of funding source])
  sec("reporting-guidelines",[Reporting checklist])
  sec("abbreviations",[Abbreviations])
  if part!="preview" and has(s("appendix")){block([Appendices are supplied separately with supporting information.])}
  if part=="preview"{sec("supplementary",[Supporting information]);}
  else{if has(s("supplementary")){block([Supporting information is supplied separately.])};}
  if not meta.is_blind and has(s("cover-letter")) and part!="preview"{block([Cover letter is supplied separately.])}
  bib([References],12pt,15.6pt)
  endnotes()
  if part=="preview"{render-appendix()}
  if revision{
    context if query(<export-art>).any(x=>x.value.kind==table) and part=="preview"{pagebreak(weak:true);separate-art(table)}
    context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      separate-art(image,legends:true)
      s("figure-legends")
    }
    if part=="preview"{separate-art(image,tail:true)}
  }else if has(s("figure-legends")){sec("figure-legends",[Figure legends])}
  if not meta.is_blind and has(s("cover-letter")){if part=="preview"{sec("cover-letter",[Cover letter])}}
  if has(s("plain-summary")){if part=="preview"{sec("plain-summary",[Plain Language Summary])}else{block([Plain language summary is supplied as a separate submission.])}}
}
