#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","review-copy","manuscript","accepted","cover-letter","cv")
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:0.5in)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(weight:"bold",style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"normal")
  show heading: set block(width:100%,above:0pt,below:0pt,sticky:true)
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
    section("Acknowledgements","acknowledgements")
    section("Funding","funding")
    section("Competing interests","conflicts")
    section("Ethics approval","ethics")
    section("Author biographies","author-bios")
    section("Data availability","data-availability")
  }
  let refs()={
    let entries=s("bib_entries")
    let rows=if entries==none{()}else{entries}
    let groups=(("References",rows.filter(e=>e.at("type",default:"") not in ("legal_case","legislation","bill"))),("Cases Cited",rows.filter(e=>e.at("type",default:"")=="legal_case")),("Statutes Cited",rows.filter(e=>e.at("type",default:"") in ("legislation","bill"))))
    for (heading-title,items) in groups {
      if items.len()>0 or (heading-title=="References" and has(s("bib_manual"))){
        heading(numbering:none,heading-title)
        if heading-title=="References" and has(s("bib_manual")){s("bib_manual")}
        oni-bib-default(mode:"hanging",entries:items,hanging-indent:0.5in,leading:leading,entry-spacing:leading)
      }
    }
  }
  let appendix() = context if has(s("appendix")) {
    let regular=here()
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
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){context{c.update(c.at(regular))}}
  }
  let note-counter=counter("end-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    note-counter.step()
    context {
      let n=note-counter.get().first()
      [#metadata((n:n,body:f.body))<end-note>#link(label("end-note-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context {
    let entries=query(<end-note>).map(v=>v.value)
    if entries.len()>0 or has(s("endnotes")){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries{
        block(width:100%,above:15.6pt,{
          [#metadata(none)#label("end-note-"+str(e.n))]
          grid(columns:(0.35in,1fr),str(e.n)+".",e.body)
        })
      }
      if has(s("endnotes")){s("endnotes")}
    }
  }
  let hidden-slot(k)={
    show figure:f=>pdf.artifact([#metadata(none)])
    show table:none
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak):none
    show footnote:none
    show pagebreak:none
    pdf.artifact(s(k))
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
      [#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note))<display-record>]
      if not export {
        block(width:100%,above:6pt,below:6pt,align(left,[INSERT #f.supplement #number#if p.title!=none{[: #p.title]} — #if f.kind==table{[submit the table separately using Tables under Export file.]}else{[submit the illustration separately using Figures under Export file.]}]))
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
        if k==image{caption}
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
    let kw=g("keywords")
    if has(kw) {block([#strong[Keywords:] #kw])}
  }
  if mode=="title"{
    set page(numbering:none)
    front-title()
    if named{authors-block();private()}
  }
  else if mode=="figures"{front-title(t:[Figures]);displays(image)}
  else if mode=="tables"{front-title(t:[Tables]);displays(table)}
  else{
    if mode=="accepted" or named {
      set page(numbering:none)
      front-title()
      if named{authors-block();private()}
      counter(page).update(0)
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:top+right)
    if mode!="accepted" and not named{front-title()}
    abstract()
    if mode=="accepted" and has(s("abstract")){pagebreak(weak:true)}
    {
      show figure.where(kind:image):set figure(alt:"Separate illustration") if mode!="review-copy"
      show figure.where(kind:table):set figure(alt:"Separate table") if mode!="review-copy"
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode!="review-copy"{record(f,f.kind)}else{f}
      show table:t=>if mode!="review-copy"{record-bare(t)}else{t}
      s("body")
      appendix()
      if mode!="review-copy"{hidden-slot("figures");hidden-slot("tables")}
    }
    if mode=="review-copy"{section("Figures","figures");section("Tables","tables")}
    else{
      if has(s("figures")){block(emph[Figures are supplied separately. Select Figures under Export file.])}
      if has(s("tables")){block(emph[Tables are supplied separately. Select Tables under Export file.])}
    }
    notes()
    refs()
  }
}
