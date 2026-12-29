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
  set page(paper:"us-letter",margin:(x:43pt,top:50pt,bottom:41pt),header:context {
    let p=counter(page).get().first()
    if p==1{align(left,text(size:6pt,weight:"bold")[Submitted to Statistical Science])}
    else{grid(columns:(1fr,2fr,1fr),align:(left,center,right),if calc.even(p){str(p)}else{[]},text(size:9pt,if calc.odd(p){upper(s("short_title"))}else{""}),if calc.odd(p){str(p)}else{[]})}
  },header-ascent:55%,footer:context {if counter(page).get().first()==1{align(center,text(size:8pt)[1])}})
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.95pt,spacing:1.95pt,first-line-indent:(amount:10pt,all:false))
  set heading(numbering:"1.1.1.")
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  set table(inset:(x:2pt,y:3pt),stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)})
  show table:set text(size:9pt)
  show table:it=>align(center,block(breakable:true,stroke:(bottom:.5pt),inset:(bottom:1.5pt),it))
  show heading:set block(above:11pt,below:5pt,sticky:true)
  show heading:set text(font:latin-sans,size:10pt,weight:"bold")
  show heading.where(level:1): it=>align(center,block(sticky:true,upper(it)))
  block(below:8pt,text(font:latin-sans,size:23.3pt,weight:"bold",meta.title))
  if authors.len()>0 {
    block(below:14pt, text(font:latin-sans,size:11.7pt,weight:"bold",authors.map(a=>a.name).join(", ",last:" and ")))
  }
  if slots.at("abstract",default:[])!=[] or meta.keywords_list.len()>0 {
    block(inset:(x:95.7pt),below:12pt,{
      set par(first-line-indent:0pt)
      if slots.at("abstract",default:[])!=[]{[#emph[Abstract.] #slots.abstract]}
      if meta.keywords_list.len()>0{block(above:5pt,[#emph[Key words and phrases:] #meta.keywords_list.join(", ").])}
    })
  }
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
      render-bib(slots.bibliography,size: 9pt,leading: 2pt,entry-spacing:2pt)
    }
  }
  columns(2,gutter:24pt,{
    if authors.len()>0 {
      let entries=authors.map(a=>{
        let details=(units-for(a).join("; "),a.at("address",default:""),a.at("present_address",default:""),a.at("email",default:""),a.at("note",default:"")).filter(x=>x!="").dedup()
        if details.len()>0{[#a.name, #details.join(", ")]}
      }).filter(x=>x!=none)
      if entries.len()>0{
        footnote(numbering:n=>"",emph(entries.join(". ")))
        counter(footnote).update(0)
      }
      if "author-notes" in slots{slots.at("author-notes")}
    }
    slots.body
    back()
  })
}
