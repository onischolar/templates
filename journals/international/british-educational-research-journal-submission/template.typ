#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover-letter", "manuscript", "revision",)
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  let body-size=12pt
  let leading=1.8pt
  let heading-gap=7.8pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:body-size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:8pt,justify:false,first-line-indent:(amount:0.5in,all:true))
  set heading(numbering:none)
  show heading:set block(width:100%,above:heading-gap,below:leading,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:body-size,weight:"bold",style:"normal")
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show figure.caption:set block(width:100%,below:4pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:leading)
  show quote.where(block:true):set par(leading:leading,spacing:leading,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  let field(k,v)=if has(v){block(width:100%,[#k: #v])}
  let authors-block()={
    set par(first-line-indent:0pt)
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,strong(a.name))
      if units.len()>0{block(units.join("; "))}
      if a.at("corresponding",default:false){block[Corresponding author]}
      for (label,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("Telephone",a.at("phone",default:"")),("ORCID",a.at("orcid",default:""))){field(label,v)}
    }
  }
  let section(label,k)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let title-block(t:title)=if has(t){block(width:100%,sticky:true,below:leading,align(center,strong(t)))}
  let notice(body)=block(width:100%,above:leading,below:leading,emph(body))
  let declarations()={
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Funding","funding")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:body-size,leading:leading,entry-spacing:leading,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  let record-bare(t,export:false)=context {
    pdf.artifact([#metadata((kind:table,n:t.location(),supplement:[Table],body:t,title:none,translated:none,note:none,raw:true))<display-record>])
    if not export{pdf.artifact(block(width:100%,[Uncaptioned table — supplied separately.]))}
  }
  let record(f,k,export:false) = context {
    let p=oni-parts(f)
    if p!=none and f.kind==k {
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let number=numbering(f.numbering,n)
      [#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note))<display-record>]
      if not export {
        block(width:100%,above:6pt,below:6pt,align(left,[INSERT #f.supplement #number#if p.title!=none{[: #p.title]} — #if f.kind==table{[submit the table separately using Tables under Export file.]}else{[submit the original illustration separately.]}]))
      }
    }
  }
  let display-notes=counter("output-display-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","legends")
  show footnote.entry:f=>if mode in ("figures","tables","legends"){[]}else{f}
  let print-displays(k)=context {
    let all=query(<display-record>).map(v=>v.value).filter(x=>x.kind==k)
    for (i,x) in all.enumerate(){
      if i>0 {pagebreak(weak:true)}
      let caption=if x.title!=none{block(width:100%,sticky:k==table,[#x.supplement #x.n. #x.title])}
      if k==table{caption}
      {
        display-notes.update(0)
        show footnote:f=>context {
          display-notes.step()
          context {
            let n=display-notes.get().first()
            [#metadata((key:x.n,n:n,body:f.body))<output-display-note>#super(str(n))]
          }
        }
        x.body
      }
      if k==image{caption}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      for n in query(<output-display-note>).map(v=>v.value).filter(v=>v.key==x.n){
        block([#super(str(n.n)) #n.body])
      }
    }
  }
  let displays(k)={
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show text:_=>[]
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show footnote.entry:_=>[]
      show ref:_=>[]
      show figure.where(kind:image):set figure(alt:"Separate illustration")
      show figure.where(kind:table):set figure(alt:"Separate table")
      show figure.where(kind:image).or(figure.where(kind:table)):f=>record(f,k,export:true)
      show table:t=>if k==table{record-bare(t,export:true)}else{[]}
      s("body")
      if k==image{s("figures")}else{s("tables")}
      appendix()
    }
    print-displays(k)
    {
      show figure.where(kind:image):set figure(alt:"Illustration already included above")
      show figure.where(kind:table):set figure(alt:"Table already included above")
      show figure.where(kind:image).or(figure.where(kind:table)):_=>[]
      show table:_=>[]
      if k==image{s("figures")}else{s("tables")}
    }
  }
  let legends()=context {
    for x in query(<display-record>).map(v=>v.value).filter(x=>x.kind==image){
      block(width:100%,sticky:true,[#x.supplement #x.n. #x.title])
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
    }
  }
  let abstract()={
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      block(width:100%,{set par(first-line-indent:0pt);s("abstract")})
      parbreak()
    }
    let keys=g("keywords_list",d:())
    if keys.len()>0{block(width:100%,above:leading,below:leading,[#emph[Keywords:] #keys.join(", ")])}
  }
  let titlepage()={
    title-block()
    if named{
      authors-block()
      field("Running head",g("short_title"))
      declarations()
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="supplement"{title-block(t:[Supplementary material]);s("supplement");refs()}
  else if mode=="figures"{title-block(t:[Figures]);displays(image)}
  else if mode in ("tables","legends"){
    title-block(t:if mode=="tables"{[Tables]}else{[Figure legends]})
    if mode=="tables"{displays(table)}else{
      {
        show text:_=>[]
        show heading:_=>[]
        show math.equation:_=>[]
        show footnote:_=>[]
        show ref:_=>[]
        show figure.where(kind:image):set figure(alt:"Separate illustration")
        show figure.where(kind:table):set figure(alt:"Separate table")
        show figure.where(kind:image):f=>record(f,image,export:true)
        show figure.where(kind:table):_=>[]
        show table:_=>[]
        s("body");appendix();s("figures")
      }
      legends()
    }
  }
  else{
    if named{titlepage();pagebreak(weak:true)}
    title-block()
    abstract()
    section("Key Insights","key-insights")
    {
      let separate-art=mode=="revision"
      show figure.where(kind:image):set figure(alt:"Illustration supplied separately") if separate-art
      show figure.where(kind:table):set figure(alt:"Table supplied separately") if separate-art
      show figure.where(kind:image):f=>if separate-art{record(f,image)}else{f}
      show figure.where(kind:table):f=>if separate-art{record(f,table)}else{f}
      show table:t=>if separate-art{record-bare(t)}else{t}
      s("body")
      appendix()
      s("tables")
      s("figures")
    }
    if named{
      section("Competing interests","conflicts")
      section("Data availability","data-availability")
    }
    if has(s("ai-declaration")){
      section("AI Use Declaration","ai-declaration")
    }else if g("ai_use_status",d:"unspecified")=="not-used"{
      heading(numbering:none)[AI Use Declaration]
      [No AI tools were used in preparing this paper.]
      parbreak()
    }
    refs()
    if mode=="revision"{legends()}
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}else{notice([Supplementary material is submitted separately.])}
    }
  }
}
