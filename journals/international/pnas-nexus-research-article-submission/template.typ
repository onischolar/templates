#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let supp=mode=="supplement"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let field(t,c)=if has(c){block(width:100%,below:10pt,[#strong(t) #c])}
  let section(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:if supp{"a4"}else{"us-letter"},margin:if supp{1in}else{(x:1.25in,y:1in)},numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:10pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:false)
  show figure:set par.line(numbering:none)
  show raw.where(block:true):oni-raw-block
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:10pt,weight:"regular",style:"italic")
  set figure(numbering:if supp{"S1"}else{"1"},gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:if supp{[Fig.]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true,below:4pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  set table(align:left+top,inset:(x:3pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:if supp{"(S1)"}else{"(1)"},number-align:right)
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("nexus-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let image-alt(c)={
    if c.func()==image{
      let a=c.at("alt",default:none)
      if has(a){(a,)}else{()}
    }else if c.has("children"){
      c.children.map(image-alt).flatten()
    }else if c.has("body"){
      image-alt(c.body)
    }else{()}
  }
  let record(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    let alts=if f.kind==image{meaningful-alt(image-alt(p.body),p.title)}else{()}
    let alt=if alts.len()>0{alts.join("; ")}else{none}
    [#metadata((origin:f.location(),kind:f.kind,n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,alt:alt))<nexus-deferred>]
  }
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<nexus-deferred>).any(x=>x.value.origin==f.location()){
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#numbering(f.numbering,fnum(f))])
    }else{r}
  }
  let deferred(k)=context {
    for x in query(<nexus-deferred>).map(m=>m.value).filter(m=>m.kind==k){
      pagebreak(weak:true)
      let caption=[#strong[#x.supplement #numbering(x.numbering,x.n).] #if x.title!=none{x.title}]
      [#metadata(none)#dest(k,x.n)]
      if k==table{
        block(width:100%,below:6pt,sticky:true,caption)
        x.body
      }else{
        align(center,x.body)
        block(width:100%,above:6pt,caption)
        block(width:100%,above:4pt,[#strong[Alt text:] #if has(x.alt){x.alt}else{[Please add a description of this figure for readers who cannot see it.]}])
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
    }
  }
  block(width:100%,below:10pt,sticky:true,text(size:14pt,weight:"bold",if supp{"Supplementary Information for"}else{"Main Manuscript for"}))
  block(width:100%,below:14pt,sticky:true,text(size:14pt,meta.title))
  if authors.len()>0{
    block(authors.map(a=>[
      #a.name#if not supp and units.len()>1 and aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
      #if a in contacts{super[\*]}
    ]).join([, ]))
    if not supp{
      for (i,u) in units.enumerate(){block([#if units.len()>1{super(str(i+1))}#u])}
    }
    for a in contacts{
      field([\*Corresponding Author:],a.name)
      field([Email:],a.at("email",default:""))
      field([Mailing address:],a.at("address",default:""))
    }
    if named and available("correspondence"){field([Correspondence:],s("correspondence"))}
  }
  if not supp{
    if named{
      if available("author-contributions"){field([Author Contributions:],s("author-contributions"))}
      if available("competing-interests"){field([Competing Interest Statement:],s("competing-interests"))}
    }
    field([Classification:],g("classification"))
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  context {
    let items=query(<nexus-deferred>).map(m=>m.value)
    let images=items.filter(m=>m.kind==image)
    let tables=items.filter(m=>m.kind==table)
    let span-name(k,items)={
      let first=numbering(items.first().numbering,items.first().n)
      let last=numbering(items.last().numbering,items.last().n)
      if items.len()==1{[#k #first]}else{[#k #first to #last]}
    }
    if available("body") or available("appendix") or available("supplement") or items.len()>0{
      block(width:100%,above:14pt,below:6pt,sticky:true,strong[This PDF file includes:])
      if supp{
        if available("appendix") or available("supplement"){block[Supplementary text]}
      }else{
        if available("body"){block[Main Text]}
        if mode=="main" and (available("appendix") or available("supplement")){block[Supplementary text]}
      }
      if images.len()>0{block(span-name(if images.len()==1{[Figure]}else{[Figures]},images))}
      if tables.len()>0{block(span-name(if tables.len()==1{[Table]}else{[Tables]},tables))}
      if supp{
        if available("movie-legends"){block[Legends for Movies]}
        if available("dataset-legends"){block[Legends for Datasets]}
        if available("bibliography") or available("bib_manual"){block[SI References]}
      }
    }
  }
  pagebreak(weak:true)
  {
    show figure.where(kind:image):set figure(alt:"Figure after the references.")
    show figure.where(kind:table):set figure(alt:"Table after the references.")
    show figure.where(kind:image):record
    show figure.where(kind:table):record
    if supp{
      if available("appendix") or available("supplement"){heading(numbering:none)[Supplementary Information Text]}
      if available("appendix"){s("appendix")}
      if available("supplement"){s("supplement")}
    }else{
      section("Abstract","abstract")
      section("Significance Statement","significance")
      if available("opening"){s("opening")}
      if available("body") or available("methods"){heading(numbering:none)[Main Text]}
      if available("body"){s("body")}
      section("Materials and Methods","methods")
      section("Data Availability","data-availability")
      section("Code Availability","code-availability")
      if named{
        section("Funding","funding")
        section("Acknowledgments","acknowledgements")
      }
      if available("bibliography") or available("bib_manual"){
        heading(numbering:none)[References]
        if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt)}
        else{s("bib_manual")}
      }
      if available("figures"){s("figures")}
      if available("tables"){s("tables")}
      if available("figure-legends"){section("Figure Legends","figure-legends")}
    }
  }
  deferred(image)
  deferred(table)
  if mode == "main-only" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Appendix: Not included in this submission — export Document type → Supplementary information.]))
    }
    if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary Information: Not included in this submission — export Document type → Supplementary information.]))
    }
    if slots.at("movie-legends", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Movie Legends: Not included in this submission — export Document type → Supplementary information.]))
    }
    if slots.at("dataset-legends", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Dataset Legends: Not included in this submission — export Document type → Supplementary information.]))
    }
  }
  if mode=="main" and (available("appendix") or available("supplement") or available("movie-legends") or available("dataset-legends")){
    pagebreak(weak:true)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(supplement:[Fig.])
    if available("appendix") or available("supplement"){heading(numbering:none)[Supplementary Information Text]}
    if available("appendix"){s("appendix")}
    if available("supplement"){s("supplement")}
    section("Movie Legends","movie-legends")
    section("Dataset Legends","dataset-legends")
  }
  if supp{
    section("Movie Legends","movie-legends")
    section("Dataset Legends","dataset-legends")
    if available("bibliography") or available("bib_manual"){
      heading(numbering:none)[SI References]
      if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt)}
      else{s("bib_manual")}
    }
  }
}
