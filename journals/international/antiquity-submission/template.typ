#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "accepted", "manuscript",)
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(weight:"regular",style:"italic")
  show heading.where(level:3): set text(weight:"bold",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"normal")
  show heading: set block(width:100%,above:8.7pt,below:8.7pt,sticky:true)
  show heading: set par(first-line-indent:0pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:8.7pt,spacing:8.7pt)
  show quote.where(block:true):set text(style:"italic")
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
  let private()= {
    section("Acknowledgements","acknowledgements")
    section("AI use statement","ai-declaration")
    section("Financial support","funding")
    section("Competing interests","conflicts")
  }
  let keywords()=if meta.keywords_list.len()>0 {
    block(width:100%,[Keywords: #meta.keywords_list.join(", ")])
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else {s("bib_manual")}
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      if mode!="supplement"{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    if mode=="supplement"{
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:if mode=="supplement"{"S1"}else{appendix-number})
    set math.equation(numbering:if mode=="supplement"{"(S1)"}else{n=>[(#appendix-number(n))]})
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }
  show footnote:f=>if mode in ("manuscript","review-copy","supplement"){text(style:"italic",[ (Notes are not accepted; incorporate this text into the manuscript: #f.body)])}else{f}
  let record-bare(t,export:false)=context {
    pdf.artifact([#metadata((kind:table,n:t.location(),supplement:[Table],body:t,title:none,translated:none,note:none,raw:true))<display-record>])
    if not export{pdf.artifact(block(width:100%,[Uncaptioned table — add a caption before submission. The original is in the tables after the references.]))}
  }
  let record(f,k,export:false) = context {
    let p=oni-parts(f)
    if p!=none and f.kind==k {
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let number=numbering(f.numbering,n)
      [#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note))<display-record>]
      if not export {
        block(width:100%,above:6pt,below:6pt,align(left,[INSERT #f.supplement #number#if p.title!=none{[: #p.title]} — #if f.kind==table{[see the tables after the references, or select Tables under Export file.]}else{[submit the illustration separately using Figures under Export file.]}]))
      }
    }
  }
  let display-notes=counter("output-display-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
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
      let selection=calc.max(0,int(calc.floor(g("display_index",d:0))))
      let items=if selection==0{all}else{all.slice(calc.min(selection - 1,all.len()),calc.min(selection,all.len()))}
      for (i,x) in items.enumerate(){
        if i>0 {pagebreak(weak:true)}
        let caption=if x.title!=none{block(width:100%,sticky:k==table,[#x.supplement #x.n. #x.title])}
        if k==table{caption}
        {
          show footnote:f=>context {
            display-notes.step()
            context {
              let n=display-notes.get().first()
              [#metadata((n:n,body:f.body))<output-display-note>#super(str(n))]
            }
          }
          x.body
        }
        if k==image{caption}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }
      if selection==0 {
        show figure.where(kind:image):set figure(alt:"Illustration already included above")
        show figure.where(kind:table):set figure(alt:"Table already included above")
        show figure.where(kind:image).or(figure.where(kind:table)):_=>[]
        show table:_=>[]
        if k==image {s("figures")}else{s("tables")}
      }
    }
    context {
      for n in query(<output-display-note>).map(v=>v.value){
        block([#super(str(n.n)) #n.body])
      }
    }
  }
  let legends()=context {
    let all=query(<display-record>).map(x=>x.value).filter(x=>x.kind==image)
    if all.len()>0 or has(s("figure-legends")){
      heading(numbering:none)[Figure captions]
      for v in all{
        if v.title!=none{block([#v.supplement #v.n. #v.title])}
        if v.translated!=none{block(v.translated)}
        if v.note!=none{block(v.note)}
      }
      if has(s("figure-legends")){s("figure-legends")}
    }
  }
  let notice(k,t) = if has(s(k)) {
    block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  }
  if mode=="title"{
    front-title()
    if named {authors-block();private()}
  }else if mode=="figures"{front-title(t:[Figures]);displays(image)}
  else if mode=="tables"{front-title(t:[Tables]);displays(table)}
  else if mode=="supplement"{
    front-title(t:[Supplementary material])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement")
    appendix()
    refs()
  }else{
    front-title()
    if named {authors-block()}
    section("Abstract","abstract")
    keywords()
    {
      show figure.where(kind:image):set figure(alt:"Separate illustration") if mode=="manuscript"
      show figure.where(kind:table):set figure(alt:"Separate table") if mode=="manuscript"
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode=="manuscript"{record(f,f.kind)}else{f}
      show table:t=>if mode=="manuscript"{record-bare(t)}else{t}
      s("body")
      if mode=="manuscript"{
        {
          show figure.where(kind:image):set figure(alt:"Separate illustration")
          show text:_=>[]
          show figure.where(kind:image):f=>record(f,image,export:true)
          s("figures")
        }
        {
          show figure.where(kind:table):set figure(alt:"Separate table")
          show text:_=>[]
          show figure.where(kind:table):f=>record(f,table,export:true)
          show table:t=>record-bare(t,export:true)
          s("tables")
        }
      }else{section("Figures","figures");section("Tables","tables")}
    }
    if named{private()}
    if mode=="review-copy"{appendix()}
    else{notice("appendix",[Appendices are submitted separately. Select Supplementary material under Export file.])}
    section("Data availability","data-availability")
    refs()
    if mode=="manuscript"{
      legends()
      context {
        let all=query(<display-record>).map(x=>x.value).filter(x=>x.kind==table)
        for v in all {
          pagebreak(weak:true)
          if v.title!=none{block(width:100%,sticky:true,strong([#v.supplement #v.n. #v.title]))}
          v.body
          if v.note!=none{block(v.note)}
          if v.translated!=none{block(v.translated)}
        }
        show figure.where(kind:table):set figure(alt:"Table already included above")
        show figure.where(kind:table):_=>[]
        show table:_=>[]
        s("tables")
      }
      notice("figures",[Figures are submitted separately. Select Figures under Export file.])
    }else{section("Figure captions","figure-legends")}
    if mode=="review-copy"{section("Supplementary material","supplement")}
    else{notice("supplement",[Submit supplementary material as a separate file. Select Supplementary material under Export file.])}
  }
}
