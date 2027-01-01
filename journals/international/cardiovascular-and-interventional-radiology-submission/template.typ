#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("consent-publication","data-availability","ethics-statement","competing-interests","consent-participate","animal-studies","sponsor-role","funding","author-contributions","ai-declaration","ai-methods","code-availability","statistics-methods","integrity-statement") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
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
        block(width:100%,[#if x in c{[#[Corresponding author: ]]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:10pt,[#x.name: #x.orcid]))}
    }
  }
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:14pt,meta.title))}
  let author-front()={
    title-line()
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote(numbering:n=>"",[#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ #[Present address:] #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    contact()
    if has(g("corresponding_phone")){block([Telephone: #g("corresponding_phone")])};if has(g("corresponding_fax")){block([Fax: #g("corresponding_fax")])}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en",region:"US")
  set par(leading:13pt,spacing:13pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:14pt,below:13pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:4):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(.3em)]
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set footnote(numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption: set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  show figure.caption: set text(size:10pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, announce:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
      if main and announce{block(width:100%,[#f.supplement #if n!=none{n}  #if f.kind==table{[appears after the references.]}else{[is supplied separately.]}])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);if main and announce{block([Table appears after the references.])}}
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
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,{set par(leading:13pt,spacing:13pt);caption})}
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
            counter(math.equation).update(0)
            set math.equation(numbering:n=>"("+letter+"."+str(n)+")")
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:5pt,sticky:true,strong([#[Appendix] #letter. #if h.body!=[Appendix]{h.body}]))
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
  }
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"clinical")
  let article-label=(clinical:[Clinical Investigation],laboratory:[Laboratory Investigation],other:[Scientific Paper (Other)],review:[Review Article],case:[Case Report],protocol:[Study Protocol],brief:[Short Communication],letter:[Letter to the Editor]).at(article)
  let abstract-sections()={
    let groups=(((("abstract-background","abstract-objective"),[Purpose]),(("abstract-methods",),[Materials and Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusion])))
    if article!="letter" or part=="preview"{
      if has(s("abstract")) or groups.any(x=>x.first().any(k=>has(s(k)))) or has(g("trial_registration")) or has(g("evidence_level")){
        heading(numbering:none,[Abstract]);s("abstract")
        for (ks,label) in groups{if ks.any(k=>has(s(k))){if article in ("review","case"){ks.map(s).join([ ]);parbreak()}else{block([*#label:* #ks.map(s).join([ ])])}}}
        if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
        if has(g("evidence_level")){block([Level of Evidence: #g("evidence_level")])}
      }
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    }else{
      if has(s("abstract")) or groups.any(x=>x.first().any(k=>has(s(k)))){block([Abstract is not required for letters; see complete proof.])}
      if meta.keywords_list.len()>0{block([Keywords remain available in the complete proof.])}
    }
  }
  let manuscript-body()={
    let body=oni-run-in-headings(s("body"))
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let method=false
    let done=false
    let extra(level:2)=if has(s("ai-methods")){heading(numbering:none,level:level,[Use of artificial intelligence]);s("ai-methods")}
    for e in nodes{if e.func()==heading and e.at("depth",default:0)==1{if method and not done{extra();done=true};method=e.body in ([Methods],[Materials and Methods],[Materials and methods],[Methodology])};e}
    if not done{extra(level:1)}
  }
  let title-page()={
    block(article-label);author-front()
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    let keys=(([Funding],("funding","sponsor-role")),([Conflict of Interest],("competing-interests",)),([Ethical approval],("ethics-statement","animal-studies")),([Informed consent],("consent-participate",)),([Consent for publication],("consent-publication",)))
    if has(s("body")) or keys.any(x=>x.last().any(k=>has(s(k)))){
      heading(numbering:none,[Compliance with Ethical Standards])
      for (l,ks) in keys{heading(numbering:none,level:2,l);for k in ks{if has(s(k)){s(k);parbreak()}}}
    }
    sec("author-contributions",[Author contributions]);sec("data-availability",[Data availability]);sec("code-availability",[Code availability])
  }
  if part=="graphical-abstract"{set page(width:254mm,height:254mm*9/16,margin:8mm,numbering:none);set text(font:("Arial",)+latin-sans,size:12pt);if has(meta.title){align(center,text(size:16pt,weight:"bold",meta.title))};show figure:f=>f.body;s("graphical-abstract");sec("visual-takeaway",[Conclusion]);return}
  if part=="title-page"{title-page();return}
  if part=="reporting-checklist"{title-line();if not meta.is_blind{sec("reporting-checklist",[Reporting checklist])};return}
  if part=="data-availability"{title-line();sec("data-availability",[Data availability statement]);return}
  if part=="cover-letter"{if meta.is_blind{title-line()}else{title-page();sec("cover-letter",[Cover letter])};return}
  if part in ("figures","tables","captions","supplement"){
    if part=="supplement"{
      title-line()
      sec("supplementary",[Supporting Information])
      sec("supplementary-caption",[Supplementary Legends])
      if not meta.is_blind{sec("reporting-checklist",[Reporting Checklist])}
      bib([References],10pt,13pt)
    }else{
      source-art({manuscript-body();s("tables");s("figures");render-appendix()})
      separate-art(if part=="tables"{table}else{image},legends:part=="captions")
      if part=="captions"{s("figure-legends")}
    }
    return
  }
  if not meta.is_blind or part=="preview"{title-page();if has(s("body")){pagebreak(weak:true)}}else{title-line()}
  counter(footnote).update(0)
  abstract-sections()
  sec("abbreviations",[Abbreviations])
  counter(heading).update(0)
  source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true,announce:false)
  bib([References],10pt,13pt)
  separate-art(table,tail:true)
  separate-art(image,tail:true)
  sec("figure-legends",[Additional figure legends])
  if part=="preview"{
    sec("supplementary",[Supplementary information]);sec("supplementary-caption",[Supplementary legends]);sec("graphical-abstract",[Visual Abstract]);sec("visual-takeaway",[Visual abstract conclusion])
    if not meta.is_blind{sec("reporting-checklist",[Reporting checklist]);sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary information is supplied separately.])}
    if has(s("graphical-abstract")) or has(s("visual-takeaway")){block(if article=="letter"{[Visual abstract is not accepted for letters; see complete proof.]}else{[Visual abstract is supplied separately.]})}
    if not meta.is_blind and has(s("reporting-checklist")){block([Reporting checklist is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
