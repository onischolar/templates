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

  let face=("Times New Roman",)+latin-serif
  let conf=g("conference_name",d:"World Congress on Computational Mechanics (WCCM) / ECCOMAS Congress")
  let place-info=g("conference_place")
  let mark(n)=if n==0{text("*")}else if n==1{[†]}else if n==2{[‡]}else{str(n+1)}
  let idx(a)=units(a).map(u=>orgs.position(o=>o.name==u.name))
  let names=authors.map(a=>a.name)
  set page(paper:"a4",margin:(top:43.5mm,bottom:43.5mm,left:25mm,right:25mm),numbering:none,
    header:context {
      set text(font:face,size:10pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
      if counter(page).get().first()==1{
        align(right,{
          conf
          if has(place-info){parbreak();place-info}
        })
      }else if named {align(center,names.join(", "))}
    },
    footer:context align(center,text(font:face,size:10pt,counter(page).display("1"))))
  set text(font:face,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:5mm,justify:true,leading:2.4pt,spacing:2.4pt)
  set heading(numbering:"1.1")
  show heading:set text(font:face,size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):upper
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(font:face,size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:10pt)
  {
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,{
      text(size:14pt,weight:"bold",upper(meta.title))
      if authors.len()>0{
        v(12pt)
        text(weight:"bold",authors.map(a=>[#upper(a.name)#if idx(a).len()>0{super(idx(a).map(mark).join([,]))}]).join([, ]))
      }
      for (j,u) in orgs.enumerate(){
        v(12pt)
        text(size:11pt,[#mark(j) #u.name])
        let emails=authors.filter(a=>units(a).any(x=>x.name==u.name)).map(a=>a.at("email",default:"")).filter(has).dedup()
        if emails.len()>0{parbreak();text(size:11pt,[e-mail: #emails.join(", ")])}
      }
    })
    if meta.keywords_list.len()>0{
      v(12pt)
      [*Key words:* #meta.keywords_list.join(", ").]
      parbreak()
    }
    if has(s("abstract")){
      v(12pt)
      set par(first-line-indent:0pt,justify:true,leading:2.4pt,spacing:2.4pt)
      [*Summary.* #emph(s("abstract"))]
      parbreak()
    }
  }
  slots.body
  if named and has(s("acknowledgements")){heading(numbering:none)[ACKNOWLEDGMENTS];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:2.4pt,entry-spacing:2.4pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:12pt,leading:2.4pt,entry-spacing:2.4pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

