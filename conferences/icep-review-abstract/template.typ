#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let e(a)=a.at("email",default:"")
  let emails=people.map(e).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,columns:1,numbering:none)
  set columns(gutter:0pt)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:"en",top-edge:.8em,bottom-edge:-.2em)
  set par(justify:true,first-line-indent:(amount:4mm,all:true),leading:2.5pt,spacing:2.5pt)
  show: oni-figures
  set figure(gap:5pt)
  show figure: set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  set table(inset:3pt,align:left+top)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",supplement:[Eq.],number-align:right)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:2pt)
  set heading(numbering:none)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show heading:set block(width:100%,above:6pt,below:3pt,sticky:true)
  show heading.where(level:2):set text(size:10.5pt,weight:"bold",style:"italic")
  let centerline(value,size:10pt,weight:"regular",gap:2pt)=if has(value){
    block(width:100%,below:gap,sticky:true,{
      set text(size:size,weight:weight)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:0pt)
      align(center,value)
    })
  }
  let front=block(width:100%,{
    centerline(meta.title,size:16pt,weight:"bold",gap:8pt)
    if people.len()>0{
      centerline(people.map(a=>[#a.name#if orgs.len()>1 and units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ]),size:11pt,gap:4pt)
      for (i,u) in orgs.enumerate(){centerline([#if orgs.len()>1{super(str(i+1))}#u])}
      for address in emails{centerline(address)}
    }
  })
  front
  let mark(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,f.counter.at(f.location()).first())}
    pdf.artifact([#metadata((kind:f.kind,n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<icep-supporting> #block(width:100%,above:4pt,below:4pt,[#if f.kind==table{[Table]}else{[Figure]} #if n!=none{n} follows on Supporting Figures and Tables.])])
  }
  let mark-table(t)=pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:none))<icep-supporting> #block(above:4pt,below:4pt)[Uncaptioned table follows on Supporting Figures and Tables.]])
  {
    show figure.where(kind:image).or(figure.where(kind:table)):mark
    show table:mark-table
    if has(s("abstract")){s("abstract")}
    if meta.keywords_list.len()>0{block(width:100%,below:6pt,[#strong[#emph[Keywords]—]#meta.keywords_list.join(", ")])}
    if has(s("body")){s("body")}
  }
  if not meta.is_blind and has(s("acknowledgements")){
    block(width:100%,above:4pt,[Acknowledgments are not included in the review abstract; retain them for the final manuscript.])
  }
  if has(s("appendix")){
    block(width:100%,above:4pt,[Appendices are outside the review abstract format. Retain them in the final manuscript.])
  }
  let bibmanual=s("bib_manual")
  let bibliography=s("bibliography")
  if has(bibmanual) or has(bibliography){
    heading(numbering:none)[References]
    if has(bibliography){render-bib(bibliography,size:9pt,leading:2pt,entry-spacing:2pt)}
    else if has(bibmanual){render-bib(bibmanual,size:9pt,leading:2pt,entry-spacing:2pt)}
  }
  context {
    let graphics=query(<icep-supporting>).map(x=>x.value)
    if graphics.len()>0 or has(s("supporting-material")){
      pagebreak(weak:true)
      heading(numbering:none)[Supporting Figures and Tables]
      for item in graphics{
        let caption()=if has(item.title){block(width:100%,sticky:item.kind==table,below:5pt,align(center,[#if item.kind==table{[Table]}else{[Fig.]} #if item.n!=none{[#item.n. ]}#item.title]))}
        if item.kind==table{caption()}
        item.body
        if item.kind==image{v(5pt);caption()}
        if has(item.translated){item.translated}
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
        parbreak()
      }
      if has(s("supporting-material")){s("supporting-material")}
    }
  }
}
