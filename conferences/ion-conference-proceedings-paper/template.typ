#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let people=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  let a4=m("paper_size",d:"letter")=="a4"
  set page(paper:if a4{"a4"}else{"us-letter"},margin:if a4{(x:.59in,y:1.18in)}else{(x:.75in,y:1in)},numbering:none,header:none,footer:none)
  set text(font:if m("font_family",d:"times")=="calibri"{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif},size:10pt,lang:"en",hyphenate:true,top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,leading:2pt,spacing:5pt,first-line-indent:(amount:12pt,all:true))
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:2):set block(width:100%,sticky:true,above:8pt,below:5pt)
  show heading.where(level:3):set block(width:100%,sticky:true,above:8pt,below:5pt)
  show heading.where(level:1):h=>context{
    block(width:100%,sticky:true,above:8pt,below:5pt,upper([#if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}#h.body]))
  }
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[FIGURE])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(kind:table):it=>context block(width:100%,sticky:true,{
    strong([TABLE #it.counter.display(it.numbering)])
    v(10pt)
    emph(it.body)
  })
  show figure.caption.where(kind:image):it=>context block(width:100%,align(center,[#strong[FIGURE #it.counter.display(it.numbering)] #it.body]))
  set table(align:left+top,inset:3pt)
  show table:set par(first-line-indent:0pt)
  show footnote:f=>[ (Note: #f.body; move to Notes before References for submission.)]
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote.entry:_=>[]
  if has(meta.title){block(width:100%,below:9pt,align(center,text(size:24pt,weight:"bold",meta.title)))}
  if people.len()>0{
    block(width:100%,below:4pt,align(center,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}]).join([, ])))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,emph([#super(str(i+1)) #u])))}
  }
  if not meta.is_blind and has(s("author-biographies")){
    heading(numbering:none)[Biography]
    s("author-biographies")
  }
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  oni-run-in-headings(s("body"))
  if not meta.is_blind and has(s("acknowledgements")){
    heading(numbering:none)[Acknowledgments]
    s("acknowledgements")
  }
  if has(s("appendix")){
    context{
      let old-f=counter(figure.where(kind:image)).get()
      let old-t=counter(figure.where(kind:table)).get()
      let old-e=counter(math.equation).get()
      let ap=s("appendix")
      let nodes=ap.fields().at("children",default:(ap,))
      let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{numbering("A.1",i+1,..ns.pos().slice(1))})
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:8pt,below:4pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
          show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          nodes.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:nodes.len())).join()
        }
      }
      counter(figure.where(kind:image)).update(old-f)
      counter(figure.where(kind:table)).update(old-t)
      counter(math.equation).update(old-e)
    }
  }
  if has(s("notes")){heading(numbering:none)[Notes];s("notes")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{render-bib(s("bib_manual"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
  }
  context if m("peer_review",d:false) and counter(page).get().first()>15{block(width:100%,text(style:"italic",[Papers for peer review may not exceed 15 pages. Shorten the manuscript before submission.]))}
}
