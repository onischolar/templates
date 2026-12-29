#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": latin-serif, latin-sans

#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(af).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let sr=latin-serif
  let sn=("Arial",)+latin-sans
  let blue=rgb("#0000ff")
  let t(b,n:11pt,f:sr)=text(font:f,size:n,top-edge:n,bottom-edge:0pt,b)
  let lead=1.65pt
  let short-title=if has(get("running_title")) {get("running_title")} else {meta.title}
  let short-author=if has(get("running_authors")) {get("running_authors")} else if aa.len()>2 {nm(aa.first())+" et al."} else {aa.map(nm).join(", ")}
  set document(title:meta.title,author:aa.map(nm))
  set page(paper:"a4",margin:(top:141.75pt,bottom:113.4pt,x:79.4pt),header-ascent:20.55pt,
    header:context {
      let n=counter(page).get().first()
      if n>1 {
        let s=if calc.even(n) {if blind {""} else {short-author}} else {short-title}
        if has(s) {align(center,block(width:100%,{set par(leading:2pt,spacing:2pt);emph(t(s,n:10pt))}))}
      }
    })
  set text(font:sr,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:lead,spacing:lead)
  set footnote.entry(indent:0pt,separator:line(length:43mm,stroke:.5pt),clearance:5pt,gap:2pt)
  show footnote.entry:set text(font:sr,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  set heading(numbering:(..nums)=>{
    let arr=nums.pos()
    if arr.len()<=3 {arr.map(str).join(".")+if arr.len()==1 {"."} else {""}}
  })
  show heading:it=>block(width:100%,above:12.65pt,below:12.65pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    set text(font:sn,size:11pt)
    pad(left:if it.level>1 {5mm} else {0pt},{
      if it.numbering!=none and it.level < 4 {counter(heading).display(it.numbering);h(.42em)}
      if it.level==1 {strong(it.body)} else if it.level==4 {underline(it.body)} else {it.body}
    })
  })
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:it=>align(if it.kind==table {left} else {center},{
    set par(first-line-indent:0pt,justify:false,leading:1.6pt,spacing:1.6pt)
    t(it,n:10pt)
  })
  show table:set text(size:10pt,top-edge:10pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:1.6pt,spacing:1.6pt)
  set table(align:center,inset:(x:4pt,y:2.5pt),stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)})
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show ref:it=>{
    let target=it.element
    if target!=none and target.func()==figure {
      let k=target.kind
      let n=target.counter.at(target.location()).first()
      link(it.target,[#(if k==table {"Table"} else {"Fig."}) #text(fill:blue,str(n))])
    } else if target!=none and target.func()==math.equation {
      let n=counter(math.equation).at(target.location()).first()
      link(it.target,[Eq. #text(fill:blue,numbering("(1)",n))])
    } else {it}
  }
  let cent(b,n:11pt,f:sr)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:(if n==16pt {2.45pt} else if n==12pt {1.85pt} else {1.4pt}),spacing:1.4pt)
    t(b,n:n,f:f)
  })
  v(46.75pt)
  cent(meta.title,n:16pt,f:sn)
  if aa.len()>0 {
    v(16pt)
    let others=aa.filter(a=>not a.at("corresponding",default:false) and has(a.at("email",default:"")))
    let note(a)={
      let email=a.at("email",default:"")
      let role=a.at("academic_title",default:"")
      let corr=a.at("corresponding",default:false)
      if has(email) and (corr or others.contains(a)) {
        let mark=if corr {"*"} else {numbering("a",others.position(b=>b==a)+1)}
        footnote(numbering:n=>mark,{
          if corr {[Corresponding author]; if has(role) {[, ]} else {[. ]}}
          if has(role) {[#role, ]}
          [E-mail: #mail(email)]
        })
      }
    }
    cent(aa.map(a=>{
      let ids=af(a).map(u=>keys.position(k=>k==u.name)+1).dedup()
      nm(a)
      if ids.len()>0 {super(ids.map(str).join(","))}
      note(a)
    }).join([, ]),n:12pt,f:sn)
    if keys.len()>0 {
      v(12pt)
      for (j,k) in keys.enumerate() {
        cent(emph([#super(str(j+1))#unit(k)]),n:9.5pt,f:sn)
      }
    }
  }
  v(29pt)
  if "abstract" in slots and has(slots.abstract) {
    block(width:100%,{
      set text(font:sr,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,tracking:-.12pt)
      set par(first-line-indent:0pt,justify:true,leading:1pt,spacing:1pt)
      strong(t([Abstract.],n:9.5pt,f:sn));h(.6em);slots.abstract
    })
  }
  if meta.keywords_list.len()>0 {
    v(10pt)
    block(width:100%,{
      set par(first-line-indent:0pt,justify:true,leading:1.4pt,spacing:1.4pt)
      strong(t([Keywords:],n:9.5pt,f:sn));h(.6em)
      t(meta.keywords_list.sorted(key:lower).join("; "),n:10.5pt)
    })
  }
  v(13pt)
  {
    show regex("\\[[0-9][0-9,; –-]*\\]"):set text(fill:blue)
    slots.body
  }
  if not blind and "acknowledgements" in slots and has(slots.acknowledgements) {
    heading(level:1,numbering:none,[Acknowledgments])
    slots.acknowledgements
  }
  if has(get("data_availability")) {
    heading(level:1,numbering:none,[Data availability])
    get("data_availability")
  }
  if not blind and has(get("funding_statement")) {
    heading(level:1,numbering:none,[Funding])
    get("funding_statement")
  }
  if not blind and has(get("competing_interests")) {
    heading(level:1,numbering:none,[Conflicts of interest])
    get("competing_interests")
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    heading(level:1,numbering:none,[References])
    set text(font:sr,size:10pt,top-edge:10pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:false,leading:1.55pt,spacing:1.55pt)
    slots.at("bib_manual", default: none)
    for e in slots.bib_entries {
      let item=par(hanging-indent:17.85pt,[#box(width:17.85pt)[#str(e.index).]#e.body])
      let dest=e.at("target",default:none)
      if dest==none {item} else {[#item#label(dest)]}
    }
  }
  if "appendix" in slots {slots.appendix}
}
