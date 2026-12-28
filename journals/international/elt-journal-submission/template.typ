#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let image-alts(c,t)={
    if c==none{return ()}
    if c.func()==image {
      let a=c.at("alt",default:none)
      return (if has(a) and a!=number-text(t){a}else{none},)
    }
    let result=()
    if c.has("children"){for x in c.children{result+=image-alts(x,t)}}
    if c.has("body"){result+=image-alts(c.body,t)}
    result
  }
  let real-alt(p)=if p==none{()}else{image-alts(p.body,p.title)}
  let alt-line(values)={
    let supplied=values.filter(v=>v!=none)
    if supplied.len()>0{[Alt text: #supplied.join("; ")]}
    if supplied.len()==0 or values.any(v=>v==none){
      if supplied.len()>0{linebreak()}
      [Alt text: Add a distinct image description before submission.]
    }
  }
  let mode=g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","accepted","manuscript")
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:0.5in)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):h=>block(width:100%,above:leading,below:leading,sticky:true,underline(h.body))
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(width:100%,above:leading,below:leading,sticky:true)
  set enum(numbering:"1a")
  show heading: set par(first-line-indent:0pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry: set par(leading:leading,spacing:leading,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:leading,spacing:leading)
  set math.equation(numbering:"(1)")
  show raw.where(block:true): oni-raw-block
  let section(t,k) = {
    if has(s(k)) {
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title) = if has(t) {block(width:100%,above:0pt,below:8.7pt,sticky:true,align(left,strong(t)))}
  let authors-block() = {
    set par(first-line-indent:0pt)
    for a in authors {
      let ids = aff(a)
      block(width:100%,sticky:true,[#a.name#if ids.len()>0 {[ — #ids.join("; ")]}])
      if a.at("corresponding",default:false) {block([Corresponding author])}
      for field in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")) {
        if has(field) {block(field)}
      }
    }
  }
  let private()={
    if has(s("acknowledgements")){block(above:leading,emph[ELT Journal does not request acknowledgements to colleagues or students. Review this text before submission.]);s("acknowledgements")}
    section("Funding","funding")
    section("Competing interests","conflicts")
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")){
    heading(numbering:none)[References]
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
    }else{s("bib_manual")}
  }
  let nc=counter("elt-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<elt-endnote>#super(str(n))]
    }
  }
  let notes()=context{
    let entries=query(<elt-endnote>).map(v=>v.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for n in entries.map(e=>e.n).dedup(){
        let e=entries.find(e=>e.n==n)
        block(width:100%,above:leading,[#super(str(e.n)) #e.body])
      }
      s("notes")
    }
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
  let inline-alt(f)=context {
    let p=oni-parts(f)
    let values=real-alt(p)
    show figure.caption:c=>[#c#linebreak()#alt-line(values)]
    f
  }
  let record-bare(t,export:false)=context {
    pdf.artifact([#metadata((kind:table,n:t.location(),supplement:[Table],body:t,title:none,translated:none,note:none,raw:true))<display-record>])
    if not export{pdf.artifact(block(width:100%,[Uncaptioned table — select Tables under Export file for the original.]))}
  }
  let record(f,k,export:false) = context {
    let p=oni-parts(f)
    if p!=none and f.kind==k {
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let number=numbering(f.numbering,n)
      [#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,alt:real-alt(p)))<display-record>]
      if not export {
        block(width:100%,above:6pt,below:6pt,align(left,[INSERT #f.supplement #number#if p.title!=none{[: #p.title]} — #if f.kind==table{[submit the table separately using Tables under Export file.]}else{[submit the illustration separately using Figures under Export file.]}]))
        if f.kind==image{block(width:100%,alt-line(real-alt(p)))}
      }
    }
  }
  let display-notes=counter("output-display-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","legends")
  show footnote.entry:f=>if mode in ("figures","tables","legends"){[]}else{f}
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
    context {
      let all=query(<display-record>).map(v=>v.value)
      let items=all
      for (i,x) in items.enumerate(){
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
        if k==image{caption; block(width:100%,alt-line(x.alt))}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        for n in query(<output-display-note>).map(v=>v.value).filter(v=>v.key==x.n){
          block([#super(str(n.n)) #n.body])
        }
      }
      {
        show figure.where(kind:image):set figure(alt:"Illustration already included above")
        show figure.where(kind:table):set figure(alt:"Table already included above")
        show figure.where(kind:image).or(figure.where(kind:table)):_=>[]
        show table:_=>[]
        if k==image {s("figures")}else{s("tables")}
      }
    }
  }
  let abstract()=if has(s("abstract")){
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  if mode=="title"{
    front-title()
    if named{authors-block();section("Author biography","author-biography")}
  }
  else if mode=="figures"{front-title(t:[Figures]);displays(image)}
  else if mode=="tables"{front-title(t:[Tables]);displays(table)}
  else if mode=="supplement"{front-title(t:[Supplementary material]);s("supplement")}
  else{
    front-title()
    if named{authors-block()}
    abstract()
    {
      show figure.where(kind:image):set figure(alt:"Separate illustration") if mode!="review-copy"
      show figure.where(kind:table):set figure(alt:"Separate table") if mode!="review-copy"
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode!="review-copy"{record(f,f.kind)}else if f.kind==image{inline-alt(f)}else{f}
      show table:t=>if mode!="review-copy"{record-bare(t)}else{t}
      s("body")
      s("figures")
      s("tables")
      appendix()
    }
    notes()
    if named{private();section("Author biography","author-biography")}
    refs()
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{block(above:leading,emph[Supplementary material is submitted separately. Select Supplementary material under Export file.])}
    }
  }
}
