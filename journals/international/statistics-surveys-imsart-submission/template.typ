#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors=if meta.is_blind{()}else{meta.authors}
  let s(k)=meta.at(k,default:"")
  let units-for(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units=authors.map(units-for).flatten().dedup()
  let aid(u)=str(units.position(v=>v==u)+1)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:133.8pt,right:134.4pt,top:116pt,bottom:124pt),header:context{
    let p=counter(page).get().first()
    if p==1{align(left,text(size:8pt)[#strong[Statistics Surveys]#linebreak()ISSN: 1935-7516])}
    else{grid(columns:(1fr,2fr,1fr),align:(left,center,right),if calc.even(p){str(p)}else{[]},text(size:8pt,style:"italic",if calc.even(p){if meta.is_blind{""}else{s("short_author")}}else{s("short_title")}),if calc.odd(p){str(p)}else{[]})}
  },header-ascent:30%,footer:context{if counter(page).get().first()==1{align(center,text(size:8pt)[1])}})
  set text(font:("New Computer Modern",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:12pt,all:false))
  set heading(numbering:"1.1.1.")
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  set table(inset:(x:2pt,y:3pt),stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)})
  show table:set text(size:9pt)
  show table:it=>align(center,block(breakable:true,stroke:(bottom:.5pt),inset:(bottom:1.5pt),it))
  show heading:set block(above:20pt,below:15pt,sticky:true)
  show heading:set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  align(center,{
    block(above:24pt,below:10pt,text(size:17.2pt,weight:"bold",meta.title))
    if authors.len()>0{
      block(below:7pt,strong(authors.map(a=>[#a.name#super(units-for(a).map(aid).join(","))]).join(", ",last:" and ")))
      for u in units{
        let emails=authors.filter(a=>u in units-for(a)).map(a=>a.at("email",default:"")).filter(e=>e!="")
        block(below:7pt,text(size:8pt)[#super(aid(u))#u#if emails.len()>0{[, e-mail: #emails.join("; ")]}])
      }
      for a in authors{
        let x=(a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:"")).filter(z=>z!="" and z not in units-for(a)).dedup()
        if x.len()>0{block(text(size:8pt)[#a.name: #x.join(", ")])}
      }
    }
  })
  if not meta.is_blind and "author-notes" in slots{slots.at("author-notes")}
  block(inset:(x:34.3pt),above:8pt,below:13pt,{
    set text(size:8pt)
    set par(leading:1.46pt,spacing:1.46pt,first-line-indent:0pt)
    if slots.at("abstract",default:[])!=[]{[#strong[Abstract:] #slots.abstract]}
    if s("msc_primary")!="" or s("msc_secondary")!=""{block(above:5pt,[#strong[MSC2020 subject classifications:] #if s("msc_primary")!=""{[Primary #s("msc_primary")]}#if s("msc_secondary")!=""{[; secondary #s("msc_secondary")]}.])}
    if meta.keywords_list.len()>0{block(above:5pt,[#strong[Keywords and phrases:] #meta.keywords_list.join(", ").])}
  })
  if not meta.is_blind and s("arxiv_id")!=""{footnote(numbering:n=>"",[arXiv: #s("arxiv_id")]);counter(footnote).update(0)}
  let part(k,n) = if slots.at(k,default:[])!=[] {heading(numbering:none,outlined:false,n);slots.at(k)}
  let back()={
    if "appendix" in slots {
      counter(heading).update(0)
      let app-num(..n)={let ns=n.pos();if ns.len()==1{[Appendix #numbering("A",ns.first()):]}else{numbering("A.1.",..ns)}}
      set heading(numbering:app-num,supplement:[Appendix])
      let a=slots.appendix
      if not a.fields().at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]}
      a
    }
    if not meta.is_blind {
      part("acknowledgements",[Acknowledgments])
      part("funding",[Funding])
      part("author-contributions",[Author Contributions])
      part("competing-interests",[Competing Interests])
    }
    part("supplementary-material",[Supplementary Material])
    part(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},[Statement on AI use])
    if slots.at("bibliography",default:none) not in (none,[]){
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size: 10pt,leading: 2pt,entry-spacing:2pt)
    }
  }
  slots.body
  back()
}
