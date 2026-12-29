#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let part=meta.at("document_part",default:"main")
  let a=if meta.is_blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[],[ ],"")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(top:30mm,bottom:25.4mm,left:25.4mm,right:25.4mm),numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:18.15pt,justify:true)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",..ns.pos())}else{numbering("1.1",..ns.pos())})
  show heading:set block(above:12pt,below:0pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:24pt,below:12pt)
  show heading.where(level:2):set text(size:14pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if meta.at("line_numbers",default:true) and part in ("main","complete")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show figure:set block(above:12pt,below:12pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  let name(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(x)=x.at("affiliation_list",default:()).map(name).filter(v=>v!="").dedup()
  let section(k,h,required:false)=if has(k) or required{
    heading(numbering:none,outlined:false,level:2,h)
    if has(k){s(k);parbreak()}
  }
  let title()={
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:12pt,align(center,text(size:24pt,weight:"bold",meta.title)))
    for x in a{
      align(center,{
        text(weight:"bold",x.name)
        if x.at("corresponding",default:false){[ (Corresponding Author)]}
        linebreak()
        for u in units(x){u;linebreak()}
        if x.at("email",default:"")!=""{x.email;linebreak()}
        if x.at("orcid",default:"")!=""{x.orcid}
      })
      v(4pt)
    }
    if has("abstract"){
      align(center,text(weight:"bold",size:14pt)[Abstract])
      block(inset:(left:10mm,right:10mm),s("abstract"))
    }
    if meta.keywords_list.len()>0{block(inset:(left:10mm,right:10mm),[Keywords: #meta.keywords_list.join(", ").])}
  }
  let bib()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none,level:2)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:0pt)}else{s("bib_manual")}
  }
  let appendix()=if has("appendix"){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..ns)=>{let vs=ns.pos();if vs.len()==1{[Appendix #numbering("A.",vs.first())]}else{numbering("A.1",..vs)}},supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    s("appendix")
  }
  if part=="graphical-abstract"{
    set page(numbering:none)
    show figure: it=>it.body
    align(center,s("graphical-abstract"))
  }else if part=="highlights"{
    set page(numbering:none)
    heading(numbering:none)[Highlights]
    s("highlights")
  }else if part=="supplement"{
    heading(numbering:none)[Supplementary data]
    s("supplementary")
    bib()
  }else{
    title()
    section("nomenclature","Nomenclature")
    s("body");s("figures");s("tables")
    section(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"},"Conflicts of interest",required:true)
    if not meta.is_blind{section("author-contributions","Author contributions",required:true);section("funding","Funding")}
    section(if meta.is_blind{"data-availability-blind"}else{"data-availability"},"Data availability")
    if not meta.is_blind{section("acknowledgements","Acknowledgments")}
    bib();appendix()
    if part=="complete"{
      section("graphical-abstract","Graphical abstract")
      section("highlights","Highlights")
      section("supplementary","Supplementary data")
    }else{
      if has("graphical-abstract"){[Graphical abstract supplied separately.];parbreak()}
      if has("highlights"){[Highlights supplied separately.];parbreak()}
      if has("supplementary"){[Supplementary data supplied separately.]}
    }
  }
}
