#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let face=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name))

  let paper=g("paper-size",d:"a4")
  let margin=(x:.7in,top:1in,bottom:1in)
  let pwidth=if paper=="a4"{210mm}else{8.5in}
  let pheight=if paper=="a4"{297mm}else{11in}
  let width=pwidth - 2 * margin.x
  let height=pheight - margin.top - margin.bottom
  let setup=(paper:if paper=="a4"{"a4"}else{"us-letter"},margin:margin,numbering:none)
  set page(..setup,columns:2)
  set columns(gutter:18pt)
  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:10pt,all:true),leading:2pt,spacing:2pt,justify:true)
  let byline(a)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    text(size:10pt,a.name)
    let department=a.at("department",default:"")
    let aff=units(a).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).dedup()
    let where=a.at("location",default:"")
    let mail=a.at("email",default:"")
    let orcid=a.at("orcid",default:"")
    if has(department){linebreak();text(size:9pt,style:"italic",department)}
    for u in aff{linebreak();text(size:9pt,style:"italic",u)}
    if has(where){linebreak();text(size:10pt,where)}
    if has(mail){linebreak();text(size:10pt,mail)}
    else if has(orcid){linebreak();text(size:10pt,orcid)}
  }))
  let front={
    set par(first-line-indent:0pt,leading:4pt,spacing:2pt,justify:false)
    block(width:100%,below:10pt,align(center,text(size:24pt,meta.title)))
    if authors.len()>0{
      for group in authors.chunks(3){
        grid(columns:group.map(_=>1fr),column-gutter:8pt,row-gutter:5pt,..group.map(byline))
        v(3pt)
      }
    }
  }
  context{
    if measure(front,width:width).height>height - 36pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,front)
    }
  }
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let funding=g("funding")
  if not meta.is_blind and has(funding){
    footnote(numbering:n=>[],funding)
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(below:5pt,{
      set text(size:9pt,weight:"bold")
      set par(first-line-indent:(amount:10pt,all:true),justify:true,leading:1.3pt)
      [#emph[Abstract]—#s("abstract")]
    })
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  if terms.len()>0{
    block(below:5pt,text(size:9pt,weight:"bold",[#emph[Keywords]—#terms.join("; ")]))
  }
  let nums(..n)={
    let a=n.pos()
    if a.len()==1{numbering("I.",a.last())}else if a.len()==2{numbering("A.",a.last())}else if a.len()==3{numbering("1)",a.last())}else{numbering("a)",a.last())}
  }
  set heading(numbering:nums)
  show heading:it=>{
    context{
      let num=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
      let title=[#num#if has(num){h(.4em)}#it.body]
      if it.level==1{block(width:100%,sticky:true,above:7pt,below:4pt,align(center,text(size:10pt,weight:"regular",smallcaps(title))))}
      else if it.level==2{block(width:100%,sticky:true,above:6pt,below:3pt,text(size:10pt,style:"italic",title))}
      else{[ #emph(title): ]}
    }
  }
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:table):smallcaps
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:7pt,below:7pt)
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
  if not meta.is_blind and has(s("acknowledgements")){
    heading(numbering:none,outlined:false,[Acknowledgment])
    s("acknowledgements")
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("bibliography")){
    if g("reference-page",d:"inline")=="separate"{pagebreak(weak:true)}
    heading(numbering:none,outlined:false,[References])
    render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:10pt)
  }
}

