#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("신명조",)+zh-serif
  let headface=("HY견고딕",)+zh-strong
  let authorface=("Gulim",)+zh-sans
  let presenter=g("presenter_index",d:1)
  let marker(n)="*"*(n+1)
  let idx(a)=units(a).map(u=>orgs.position(x=>x.name==u.name))
  let markers(a)=idx(a).map(marker).join(",")
  let authorline(en:false)={
    let aa=if en{authors.filter(a=>has(a.at("name_en",default:"")))}else{authors}
    aa.map(a=>{
      let n=authors.position(x=>x.name==a.name)+1
      let nm=if en{a.name_en}else{a.name}
      [#if n==presenter{underline(text(font:headface,weight:"bold",nm))}else{nm}#markers(a)]
    }).join([, ])
  }
  let orgline(en:false)=orgs.enumerate().filter(((j,u))=>{
    let known=has(if en{u.at("name_en",default:"")}else{u.name})
    let used=authors.any(a=>has(a.at("name_en",default:"")) and units(a).any(x=>x.name==u.name))
    known and (not en or used)
  }).map(((j,u))=>[#if en{u.name_en}else{u.name}#marker(j)]).join([, ])
  set page(paper:"a4",margin:(top:15mm,bottom:15mm,left:17mm,right:17mm),numbering:none,columns:2)
  set columns(gutter:8mm)
  set text(font:face,size:9pt,lang:"ko",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,justify:true,leading:2pt,spacing:2pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n)}else{numbering("1.1",..n)})
  show heading:set text(font:headface,size:9pt,weight:"bold")
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:1):set align(center)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set figure(gap:4pt)
  set figure.caption(separator:[ ])
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[표])
  show figure.where(kind:image):set figure(supplement:[그림])
  set table(inset:3pt)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    block(width:100%,align(center,{
      text(font:headface,size:11pt,weight:"bold",meta.title)
      if authors.len()>0{
        v(5pt)
        text(font:authorface,size:10pt,authorline())
        if orgs.len()>0{parbreak();text(font:authorface,size:10pt,orgline())}
      }
      if has(g("title_en")){v(8pt);text(font:headface,size:11pt,weight:"bold",g("title_en"))}
      if authors.any(a=>has(a.at("name_en",default:""))){
        v(5pt)
        text(font:authorface,size:10pt,authorline(en:true))
        if orgs.any(u=>has(u.at("name_en",default:""))){parbreak();text(font:authorface,size:10pt,orgline(en:true))}
      }
    }))
    v(6pt)
  })
  let ab=if has(s("abstract-en")){s("abstract-en")}else{s("abstract")}
  if has(ab){
    set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:2pt)
    [*Abstract –* #ab]
    parbreak()
  }
  slots.body
  if named and has(s("acknowledgements")){
    block(width:100%,stroke:(paint:black,thickness:.5pt,dash:"dashed"),inset:5pt,above:8pt,below:8pt,{
      align(center,strong([감사의 글]))
      parbreak()
      s("acknowledgements")
    })
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[\[참 고 문 헌\]]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:9pt,leading:2pt,entry-spacing:2pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[부록])
    s("appendix")
  }
}

