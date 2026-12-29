#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let correspond=if contacts.len()>0{contacts}else{authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(authors.filter(a=>has(a.at("email",default:""))).len(),1))}
  let section(k,h)=if has(s(k)){heading(numbering:none,level:1,outlined:false,h);s(k)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:117.65pt,right:117.65pt,top:134.65pt,bottom:163pt),header-ascent:8pt,
    header:context{
      let p=counter(page).get().first()
      if p==1{
        block(width:100%,text(size:9pt,[FACTA UNIVERSITATIS\ Series: Mechanical Engineering]))
      }else{
        block(width:100%,{
          set text(size:9pt)
          set par(justify:false,first-line-indent:0pt)
          let running=if calc.odd(p){if has(g("running_title")){g("running_title")}else{meta.title}}else{authors.map(a=>a.name).join(", ")}
          grid(columns:(auto,1fr,auto),if not calc.odd(p){str(p)}else{[]},align(center,running),if calc.odd(p){str(p)}else{[]})
        })
      }
    })
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(first-line-indent:(amount:5mm,all:true),leading:1.5pt,spacing:1.5pt,justify:true)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",ns.pos().first())}else{numbering("1.1",..ns.pos())})
  show heading:set text(size:10pt,weight:"regular")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set block(above:24pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>context {
    let label=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
    align(center,smallcaps(label+upper(h.body)))
  }
  show heading.where(level:2):set block(inset:(left:5pt))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set block(inset:(left:5pt))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:9pt,style:"italic")
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)},inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  let correspondence()={
    for a in correspond{
      [*Corresponding author:* #a.name]
      parbreak()
      let ad=if has(g("correspondence_address")){g("correspondence_address")}else{a.at("address",default:unit(a).join(", "))}
      if has(ad){ad;parbreak()}
      if has(a.at("email",default:"")){[E-mail: #a.email];parbreak()}
    }
  }
  if g("document_part",d:"main")=="submission-letter"{
    set page(header:none,numbering:none)
    if has(meta.title){block(width:100%,text(size:12pt,weight:"bold",meta.title))}
    if not meta.is_blind{correspondence();section("submission-letter",[Letter of Submission]);heading(numbering:none,level:1)[Conflict of Interest];s("competing-interests")}
    return
  }
  {
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,[#strong(g("article_type",d:"Original scientific paper"))#if correspond.len()>0{footnote(numbering:n=>"*",correspondence())}])
    if has(meta.title){block(width:100%,above:30pt,below:0pt,align(center,text(size:12pt,weight:"bold",upper(meta.title))))}
    if authors.len()>0{
      let names=authors.map(a=>[#a.name#if units.len()>1{super(unit(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]).join(", ")
      block(width:100%,above:0pt,below:12pt,align(center,text(size:12pt,weight:"bold",names)))
      for (i,u) in units.enumerate(){block(width:100%,below:if i==units.len()-1{18pt}else{0pt},align(center,[#if units.len()>1{super(str(i+1))} #u]))}
    }
    block(width:100%,inset:(x:21.25pt),{
      set text(size:9pt,style:"italic")
      set par(first-line-indent:0pt,justify:true,leading:1.35pt,spacing:1.35pt)
      if has(s("abstract")){[#strong[Abstract.] #s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Key words:] #meta.keywords_list.join(", ")])}
    })
  }
  s("body");s("figures");s("tables")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let ap=s("appendix")
    let nodes=if ap.has("children"){ap.children}else{(ap,)}
    if not nodes.any(n=>n.func()==heading and n.at("depth",default:1)==1){heading(numbering:none)[Appendix A]}
    ap
  }
  if not meta.is_blind and has(s("acknowledgements")){block(width:100%,above:12pt,text(size:9pt,[*Acknowledgement:* #s("acknowledgements")]))}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,level:1)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:1.2pt,entry-spacing:1.2pt,hanging-indent:21.25pt)}else{s("bib_manual")}
  }
  if not meta.is_blind and (has(s("submission-letter")) or has(s("competing-interests"))){block(width:100%,above:6pt,text(size:9pt,style:"italic",[Submission letter and conflict of interest are supplied separately.]))}
}
