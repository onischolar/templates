#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let idx(u)=str(orgs.position(z=>z.name==u)+1)
  let face=("Times New Roman",)+latin-serif
  let authorline=authors.map(a=>{
    let indexes=units(a).map(u=>idx(u.name)).dedup()
    [#a.name#if indexes.len()>0{super("("+indexes.join(",")+")")}]
  }).join([, ])
  let affiliation(u)={
    let persons=authors.filter(a=>units(a).any(z=>z.name==u.name))
    let emails=persons.map(a=>a.at("email",default:"")).filter(has).dedup()
    let unit-site=u.at("url",default:"")
    [#text("("+idx(u.name)+")") #u.name#if has(unit-site){[, #unit-site]}#if emails.len()>0{[ (#emails.join("; "))]}]
  }
  let header-lines(z)={
    if authors.len()>0{
      block(width:100%,below:6pt,align(center,text(size:z,authorline)))
      for u in orgs{
        block(width:100%,below:0pt,align(center,text(size:z,affiliation(u))))
      }
      let orphan=authors.filter(a=>units(a).len()==0).map(a=>a.at("email",default:"")).filter(has).dedup()
      if orphan.len()>0 {block(width:100%,align(center,text(size:z,orphan.join("; "))))}
      if has(g("affiliation-websites")){block(width:100%,align(center,text(size:z,g("affiliation-websites"))))}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))

  set page(paper:"us-letter",margin:(x:15.7mm,y:25.4mm),columns:2,numbering:none)
  set columns(gutter:18pt)
  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.14in,all:true),leading:2pt,spacing:2pt,justify:true)
  place(top,scope:"parent",float:true,clearance:12pt,{
    set par(first-line-indent:0pt,leading:5.6pt,spacing:2pt,justify:false)
    block(width:100%,below:12pt,align(center,text(size:24pt,meta.title)))
    header-lines(11pt)
  })
  if has(s("abstract")){
    block(above:0pt,below:5pt,{
      set par(first-line-indent:(amount:.14in,all:true),leading:2pt,spacing:3pt)
      text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")])
    })
  }
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{numbering("I.",a.last())}else if a.len()==2{numbering("A.",a.last())}else if a.len()==3{numbering("1)",a.last())}else{numbering("a)",a.last())}
  })
  show heading:it=>{
    let body=it.body
    context {
      let num=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
      let hbody=[#num#if has(num){h(.5em)}#body]
      if it.level==1{
        block(width:100%,sticky:true,above:8pt,below:5pt,align(center,smallcaps(hbody)))
      }else if it.level==2{
        block(width:100%,sticky:true,above:7pt,below:4pt,align(left,emph(hbody)))
      }else{
        [#emph(hbody): #h(.25em)]
      }
    }
  }
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:table):smallcaps
  show figure.caption:set text(size:8pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:7pt,below:7pt)
  show table:set text(size:8pt)
  show footnote.entry:set text(size:8pt)
  oni-run-in-headings(s("body"),levels:(3,4,5))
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
    heading(numbering:none,outlined:false,[References])
    render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:10pt)
  }
}

