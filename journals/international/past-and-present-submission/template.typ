#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let image-alts(c,t)=if c.func()==image{
    let a=c.at("alt",default:none)
    (if has(a) and a!=number-text(t){a}else{none},)
  }else{c.fields().at("children",default:()).map(x=>image-alts(x,t)).flatten()+if c.has("body"){image-alts(c.body,t)}else{()}}
  let real-alt(p)=if p==none{()}else{image-alts(p.body,p.title)}
  let alt-line(v)=if v.filter(has).len()>0 and not v.any(x=>x==none){[Alt text: #v.join("; ")]}else{[Alt text: #v.filter(has).join("; ") Add a distinct image description before submission.]}

  let mode=g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","accepted","manuscript")
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0.5in)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2): set text(weight:"regular",style:"italic")
  show heading.where(level:3): set text(weight:"bold",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"normal")
  show heading: set block(width:100%,above:if mode=="accepted"{0pt}else{15.6pt},below:if mode=="accepted"{0pt}else{15.6pt},sticky:true)
  show heading: set par(first-line-indent:0pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure(gap:6pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show quote.where(block:true):set par(leading:15.6pt,spacing:15.6pt)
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
    section("Financial support","funding")
    section("Competing interests","conflicts")
  }
  let keywords()=if meta.keywords_list.len()>0 {
    block(width:100%,sticky:true,[Keywords: #meta.keywords_list.join(", ")])
  }
  let refs()=if has(s("bib_manual")){
    block(width:100%,[This journal requires references in footnotes rather than a separate bibliography. These manually entered references are retained below for editing before submission.])
    s("bib_manual")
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
    if not export{pdf.artifact(block(width:100%,[Uncaptioned table — add a caption before submission. The original is at the end of the manuscript.]))}
  }
  let record(f,k,export:false) = context {
    let p=oni-parts(f)
    if p!=none and f.kind==k {
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let number=numbering(f.numbering,n)
      [#metadata((kind:f.kind,n:number,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,alt:real-alt(p)))<display-record>]
      if not export {
        block(width:100%,above:6pt,below:6pt,align(left,[INSERT #f.supplement #number#if p.title!=none{[: #p.title]} — #if f.kind==table{[see the tables at the end, or select Tables under Export file.]}else{[submit the illustration separately using Figures under Export file.]}]))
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
  let legends()=context {
    let all=query(<display-record>).map(x=>x.value).filter(x=>x.kind==image)
    if all.len()>0 or has(s("figure-legends")){
      heading(numbering:none)[Figure legends]
      for v in all{
        if v.title!=none{block([#v.supplement #v.n. #v.title])}
        block(alt-line(v.alt))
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
    show figure.where(kind:image): inline-alt
    s("supplement")
    appendix()
    refs()
  }else{
    front-title()
    if named {authors-block()}
    section("Abstract","abstract")
    if has(g("text_words")){block([Text words: #g("text_words")])}
    if has(g("notes_words")){block([Footnote words: #g("notes_words")])}
    keywords()
    {
      show figure.where(kind:image):set figure(alt:"Separate illustration") if mode=="accepted"
      show figure.where(kind:table):set figure(alt:"Separate table") if mode=="accepted"
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode=="accepted"{record(f,f.kind)}else if f.kind==image{inline-alt(f)}else{f}
      show table:t=>if mode=="accepted"{record-bare(t)}else{t}
      {
        set heading(numbering:none)
        show heading.where(level:1):set heading(numbering:"I")
        show heading.where(level:1): h=>block(width:100%,sticky:true,align(center,[#context numbering("I",counter(heading).at(h.location()).first()) #h.body]))
        s("body")
      }
      if mode=="accepted"{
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
    {
      show figure.where(kind:image):set figure(alt:"Separate illustration") if mode=="accepted"
      show figure.where(kind:table):set figure(alt:"Separate table") if mode=="accepted"
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if mode=="accepted"{record(f,f.kind)}else if f.kind==image{inline-alt(f)}else{f}
      show table:t=>if mode=="accepted"{record-bare(t)}else{t}
      appendix()
    }
    refs()
    if mode=="accepted"{
      legends()
      context {
        let all=query(<display-record>).map(x=>x.value).filter(x=>x.kind==table)
        for v in all {
          pagebreak(weak:true)
          if v.title!=none{block(width:100%,sticky:true,[*#v.supplement #v.n.* #v.title])}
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
