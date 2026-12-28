#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let selected-file=meta.at("document_mode",default:"submission")
  let mode=if selected-file=="manuscript" {"submission"} else {selected-file}
  let named=not meta.is_blind and mode in ("submission","complete","title-page","cover")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let declarations()={
    field([Acknowledgements],s("acknowledgements"))
    field([Contributors],s("author-contributions"))
    field([CRediT],s("credit"))
    field([Guarantor],s("guarantor"))
    field([Funding],s("funding"))
    field([Disclaimer],s("disclaimer"))
    field([Competing interests],s("conflict-of-interest"))
    field([Patient consent for publication],s("consent-publication"))
    field([Consent to participate],s("consent"))
    field([Data availability statement],s("data-availability"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    for a in authors {
      a.name
      parbreak()
      for u in units(a){u;parbreak()}
      if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}
    }
    if named {
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Present address],"present_address")) {pair(label,meta.at(k,default:""))}
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let groups=(([Background],("abstract-background","abstract-objective")), ([Methods],("abstract-design","abstract-methods")), ([Results],("abstract-results",)), ([Discussion and Conclusions],("abstract-discussion","abstract-conclusions")))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let table-groups(c,artwork:false)=if c in (none,[],[ ]) {()} else {
    let out=c.at("children",default:(c,)).fold(([],),(arr,el)=>if el.func()==parbreak{arr+([],)}else if artwork and artwork-node(el){arr+(el,[])}else{arr.slice(0,-1)+(arr.last()+el,)})
    out.filter(c=>c!=[])
  }
  let table-refs(c)=if c.func()==ref {(c.target,)}
    else if c.has("children") {c.children.map(table-refs).flatten()}
    else if c.has("body") {table-refs(c.body)}
    else if c.has("child") {table-refs(c.child)}
    else {()}
  let place-tables(body,proof:false)=context {
    let chunks=table-groups(s("tables"),artwork:true)
    let paras=table-groups(body)
    let located=query(<inline-table-position>).map(m=>m.value)
    let first=chunks.enumerate().map(((i,c))=>paras.position(p=>located.any(m=>m.index==i and m.target in table-refs(p) and located.filter(v=>v.target==m.target).len()==1)))
    let put(i)={
      show figure.where(kind:table):f=>context{
        if f.has("label") {pdf.artifact([#metadata((index:i,target:f.label))<inline-table-position>])}
        f
      }
      chunks.at(i)
      parbreak()
    }
    for (i,paragraph) in paras.enumerate() {
      if proof {
        for (j,el) in paragraph.at("children",default:(paragraph,)).filter(artwork-node).enumerate(){
          let token=(i,j)
          let node={
            show figure.where(kind:image):f=>pdf.artifact([#metadata(token)<excluded-proof-image>])
            el
          }
          if query(<excluded-proof-image>).any(m=>m.value==token){pdf.artifact(node)}else{node}
          parbreak()
        }
      }else{paragraph;parbreak()}
      for j in range(chunks.len()).filter(j=>first.at(j)==i) {put(j)}
    }
    for j in range(chunks.len()).filter(j=>first.at(j)==none) {put(j)}
  }
  let method-notes(level:2)={
    field([Patient and public involvement],s("patient-public-involvement"),level:level)
    field([Ethics statement],if named and has(s("ethics")){s("ethics")}else{s("anonymous-ethics")},level:level)
    field([Informed consent],s("anonymous-consent"),level:level)
  }
  let body-part()={
    let contents=s("body")
    let pieces=if has(contents){contents.at("children",default:(contents,))}else{()}
    let i=pieces.position(el=>el.func()==heading and el.body in ([Methods],[METHODS],[Materials and Methods],[Methodology]))
    field([Background],s("introduction"))
    field([Conceptual framework],s("conceptual-framework"))
    field([Methods],s("methods"))
    if has(s("methods")) {method-notes()}
    if i!=none and not has(s("methods")) {
      let depth=pieces.at(i).depth
      let tail=pieces.slice(i+1).position(el=>el.func()==heading and el.depth<=depth)
      let stop=if tail==none {pieces.len()}else{i+1+tail}
      pieces.slice(0,stop).join()
      method-notes(level:depth+1)
      pieces.slice(stop).join()
    }else{contents}
    parbreak()
    if i==none and not has(s("methods")) {method-notes(level:1)}
    field([Results],s("results"))
    field([Discussion and Conclusions],s("discussion"))
    field([Limitations],s("limitations"),level:if has(s("discussion")){2}else{1})
    field([Conclusions],s("conclusions"),level:if has(s("discussion")){2}else{1})
    field([Implications],s("implications"))
  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if not only and f.kind!=image {return f}
      if f.kind not in (image,table) {return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table{[appears after References.]}else{[is supplied separately. Select Export mode → Separate figures.]}]}
    }
    show table:t=>if not only {t}else{pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,num:none,supplement:[Table]))<submission-art>])}
    if only {
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:5pt,sticky:kind==table,[#strong[#item.supplement #item.num.] #if item.title!=none {item.title}])}
      if legends {caption}else if kind==table {caption;item.body}else{align(center,item.body);caption}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
    }
  }
  let supplement(include-appendix:true,include-extra:true)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if include-appendix and has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
      parbreak()
    }
    if include-extra{field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  }
  if mode=="title-page"{titlepage()}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    if mode=="tables" {
      capture-art({body-part();s("tables")},only:true)
      replay(table)
    }else{
    capture-art({for k in ("introduction","conceptual-framework","methods","anonymous-ethics","anonymous-consent","patient-public-involvement","body","results","discussion","limitations","conclusions","implications") {s(k)}},only:true)
    replay(image)
    field([Figures],s("figures"))
    }
  }else{
    if named{titlepage(with-declarations:false)}else if has(meta.title){block(width:100%,strong(meta.title))}
    abstract-part()
    if ("key-known","key-adds","key-implications").any(k=>has(s(k))){
      heading(numbering:none)[Key messages]
      field([What is already known on this topic],s("key-known"),level:2)
      field([What this study adds],s("key-adds"),level:2)
      field([How this study might affect research, practice or policy],s("key-implications"),level:2)
    }
    if ("introduction","conceptual-framework","methods","anonymous-ethics","anonymous-consent","patient-public-involvement","body","results","discussion","limitations","conclusions","implications").any(k=>has(s(k))){capture-art(place-tables(body-part()))}
    if named{declarations()}
    refs()
    context{if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure captions]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    if mode=="complete"{replay(image);field([Figures],s("figures"))}
    else if has(s("figures")){[Figures are submitted separately. Select Export mode → Separate figures.]}
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{
        if has(s("appendix")){pagebreak(weak:true);supplement(include-extra:false)}
        if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
      }
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
