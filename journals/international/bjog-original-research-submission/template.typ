#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ethics","ai-declaration","competing-interests","funding","research-funding","abstract-funding","data-availability"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right,header:context if counter(page).get().first()>1{align(right,g("short_title"))})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and g("document_part",d:"main")=="main"
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      block(width:100%,[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in equal{super("†")}])
      if has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x.at("corresponding",default:false) or has(x.at("email",default:"")) or has(x.at("address",default:"")) or has(x.at("phone",default:"")){
        block(width:100%,[#if x.at("corresponding",default:false){[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  let declaration(k,label,none-key:none)={
    head(label)
    if has(s(k)){s(k)}else if none-key!=none and g(none-key,d:false){[None declared.]}
  }
  let title-page()={
    title();identities()
    if has(g("short_title")){block(width:100%,[*Running title:* #g("short_title")])}
  }
  let abstracts()={
    let fields=(("abstract-objective",[Objective]),("abstract-design",[Design]),("abstract-setting",[Setting]),("abstract-population",[Population or Sample]),("abstract-methods",[Methods]),("abstract-outcomes",[Main Outcome Measures]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("abstract-funding",[Funding]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      head([Abstract]);if has(s("abstract")){s("abstract")}
      for (k,l) in fields{if has(s(k)){block(width:100%,[#strong(l): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    if has(s("trial-registration")){block(width:100%,[*Trial registration:* #s("trial-registration")])}
  }
  let body-with-ai()={
    let b=s("body")
    let nodes=b.at("children",default:(b,))
    let done=false
    for n in nodes{
      n
      if not done and has(s("ai-declaration")) and n.func()==heading and lower(n.body.at("text",default:"")) in ("methods","materials and methods","material and methods","patients and methods"){
        block(width:100%,[*AI disclosure:* #s("ai-declaration")]);done=true
      }
    }
    if not done and has(s("ai-declaration")){sec("ai-declaration",[AI Disclosure])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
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
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and legends{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
      if (legends or kind==table) and x.translated!=none{block(above:if legends{15.6pt}else{6pt},x.translated)}
      if (legends or kind==table) and x.note!=none{block(above:if legends{15.6pt}else{6pt},x.note)}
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
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }

  let supplement-index()={
    show selector(text).or(heading,figure,table,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    pdf.artifact(render-appendix())
  }
  let part=g("document_part",d:"main")
  let supporting()={
    head([Supporting Information])
    render-appendix()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    s("supplementary");sec("supplement-legends",[Supporting Information Legends])
  }
  if part=="cover"{title();head([Cover Letter]);if not meta.is_blind{s("cover-letter")};return}
  if part=="review-supplement"{title();head([Supplementary Information for Review]);if not meta.is_blind{s("review-supplement")};return}
  if part=="supplement"{title();supporting();refs();return}
  if part in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({body-with-ai();s("figures");s("tables")})
    if part=="legends"{
      head([Figure Captions]);s("figure-legends");separate-art(image,legends:true)
      head([Table Captions]);s("table-legends");separate-art(table,legends:true)
    }else{separate-art(if part=="tables"{table}else{image})}
    return
  }
  title-page()
  if part=="title"{return}
  if has(s("abstract")) or ("abstract-objective","abstract-design","abstract-setting","abstract-population","abstract-methods","abstract-outcomes","abstract-results","abstract-conclusions","abstract-funding").any(k=>has(s(k))) or meta.keywords_list.len()>0{pagebreak(weak:true);abstracts()}
  if has(s("body")){pagebreak(weak:true)}
  if has(s("research-funding")){sec("research-funding",[Funding])}
  if part=="complete"{body-with-ai();s("figures");s("tables")}
  else{
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        block(width:100%,[#f.supplement #n is supplied separately.])
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block(width:100%)[Table is supplied separately.]}
    body-with-ai();s("figures");s("tables");supplement-index()
  }
  if has(s("body")){
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements],required:true)}
    declaration("competing-interests",[Disclosure of Interests],none-key:"no_competing_interests")
    if not meta.is_blind{sec("author-contributions",[Contribution to Authorship],required:true)}
    sec("ethics",[Details of Ethics Approval],required:true)
    sec("funding",[Funding],required:true)
    sec("data-availability",[Data Availability Statement],required:true)
  }
  refs()
  context if has(s("figure-legends")) or has(s("table-legends")) or (part=="main" and query(<export-art>).len()>0){
    pagebreak(weak:true)
    head([Figure Captions]);s("figure-legends");if part=="main"{separate-art(image,legends:true)}
    head([Table Captions]);s("table-legends");if part=="main"{separate-art(table,legends:true)}
  }
  if part=="complete" and (has(s("appendix")) or has(s("supplementary")) or has(s("supplement-legends"))){pagebreak(weak:true);supporting()}
  else if has(s("appendix")) or has(s("supplementary")) or has(s("supplement-legends")){block(width:100%)[Supporting information is supplied separately.]}
}
