#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let a=if meta.is_blind{()}else{meta.authors}
  let named=not meta.is_blind
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_part",default:"main")
  let roman=("Latin Modern Roman","New Computer Modern")+latin-serif
  let sans=("Latin Modern Sans","New Computer Modern Sans")+latin-sans
  let units(u)=u.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.name}).filter(has).dedup()
  let full-sup=(s("supplementary"),s("supplement")).filter(has).join([#parbreak()])
  let surnames=if has(g("short_author")){g("short_author")}else if a.len()==1{a.first().name}else if a.len()>1{a.first().name+" et al."}else{""}
  let header=context{
    let p=counter(page).get().first()
    if p==1{grid(columns:(1fr,auto),align:(left,right),text(size:9pt)[Bayesian Analysis],text(size:10pt,str(p)))}
    else if calc.even(p){grid(columns:(auto,1fr),align:(left,right),text(size:10pt,str(p)),text(size:10pt,weight:"bold",style:"italic",g("short_title")))}
    else{grid(columns:(1fr,auto),align:(left,right),text(size:10pt,weight:"bold",style:"italic",if named{surnames}else{""}),text(size:10pt,str(p)))}
  }
  set document(title:meta.title,author:a.map(u=>u.name))
  set page(paper:"us-letter",margin:(x:41.2mm,top:42mm,bottom:41mm),header:header,header-ascent:10%)
  set text(font:roman,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:(..n)=>if n.pos().len()<=2{numbering("1.1",..n)}else{none})
  show heading:set text(font:sans,size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:14.4pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set block(above:14pt,below:6pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:1.5pt,spacing:0pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(stroke:(x,y)=>if y==0{(top:.6pt,bottom:.4pt)}else{none},inset:(x:3pt,y:3pt))
  set math.equation(numbering:"(1)")
  let part(k,label)=if has(s(k)){
    block(above:12pt,below:6pt,sticky:true,text(font:sans,size:9pt,weight:"bold",label))
    text(size:9pt,s(k));parbreak()
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
  let front()={
    align(center,block(width:100%,below:15pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      text(font:sans,size:17.3pt,weight:"bold",meta.title)
    }))
    if a.len()>0{
      align(center,block(width:100%,below:14pt,{
        set par(justify:false,first-line-indent:0pt)
        let entries=a.enumerate().map(((i,u))=>{
          let info=units(u)
          let mail=u.at("email",default:"")
          let addr=u.at("address",default:"")
          let paddr=u.at("present_address",default:"")
          let note=u.at("note",default:"")
          let orcid=u.at("orcid",default:"")
          let data=(if info.len()>0{info.join("; ")},if has(mail){mail},if has(addr) and addr not in info{addr},if has(paddr){[Present address: #paddr]},if has(orcid){[ORCID: #orcid]},if has(note){note},if u.at("corresponding",default:false){[Corresponding author]}).filter(has)
          [#u.name#if data.len()>0{footnote(numbering:n=>numbering("*",i+1),data.join([; ]))}]
        })
        entries.join(", ",last:" and ")
      }))
      if has(s("author-note")){footnote(numbering:n=>"",s("author-note"))}
      if has(s("present-address")){footnote(numbering:n=>"",s("present-address"))}
    }
    if named and has(g("arxiv")){footnote(numbering:n=>"",[arXiv: #g("arxiv")])}
    counter(footnote).update(0)
    if has(s("abstract")) or has(g("msc_primary")) or has(g("msc_secondary")) or meta.keywords_list.len()>0{
      block(inset:(x:26pt),above:5pt,below:12pt,{
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:1.8pt,spacing:4pt)
        if has(s("abstract")){[#text(font:sans,weight:"bold")[Abstract.]#h(.7em)#s("abstract")];parbreak()}
        if has(g("msc_primary")) or has(g("msc_secondary")){
          [#text(font:sans,weight:"bold")[MSC2020 subject classifications:] #if has(g("msc_primary")){[Primary #g("msc_primary")]}#if has(g("msc_secondary")){[; secondary #g("msc_secondary")]}.]
          parbreak()
        }
        if meta.keywords_list.len()>0{[#text(font:sans,weight:"bold")[Keywords:] #meta.keywords_list.join(", ").]}
      })
    }
  }
  if mode=="supplement"{
    align(center,block(width:100%,below:12pt,text(font:sans,size:17.3pt,weight:"bold",[Supplementary Material])))
    align(center,strong(meta.title))
    if a.len()>0{align(center,a.map(u=>u.name).join(", ",last:" and "));parbreak()}
    if has(full-sup){full-sup}
    refs()
    return
  }
  front()
  s("body")
  if has(s("appendix")){
    counter(heading).update(0)
    let an(..n)={
      let ns=n.pos()
      if ns.len()==1{numbering("A",ns.first())}else{numbering("A.1",..ns)}
    }
    set heading(numbering:an,supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,above:14pt,below:6pt,sticky:true,[Appendix #numbering("A",counter(heading).get().first()). #h.body])
    if not s("appendix").fields().at("children",default:(s("appendix"),)).any(x=>x.func()==heading and x.depth==1){heading[Appendix]}
    s("appendix")
  }
  if named{
    part("acknowledgements","Acknowledgments")
    part("funding","Funding")
    part("author-contributions","Author Contributions")
    part("competing-interests","Competing Interests")
  }
  let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
  part(ai,"Statement on AI use")
  if has(s("supplementary-material")) or has(full-sup){
    block(above:12pt,below:6pt,sticky:true,text(font:sans,size:9pt,weight:"bold")[Supplementary Material])
    if has(s("supplementary-material")){text(size:9pt,s("supplementary-material"));parbreak()}
    if has(full-sup){if mode=="complete"{full-sup}else{[Supplementary material is supplied separately.]}}
  }
  refs()
}
