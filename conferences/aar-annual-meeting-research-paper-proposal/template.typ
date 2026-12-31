#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let output=g("output",d:"complete")
  let complete=output=="complete"
  let proposal=output=="proposal"
  let program=output=="program"
  let words=(
    abstract:"Abstract for the online program",
    refs:"References",
    figures:"Figures (checking copy)",
    tables:"Tables (checking copy)",
    fund:"Funding",
    ack:"Acknowledgements",
    coi:"Disclosures",
    appendix:"Appendix",
    supp:"Supplementary material",
    figure:"Figure",
    table:"Table",
  )
  let t(k)=words.at(k)
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:none)
  set par(leading:3.6pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:t("figure"))
  show figure.where(kind:table):set figure(supplement:t("table"))
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let note-counter=counter("aar-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:it=>context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#metadata((index:i,body:it.body))<aar-note>#link(label("aar-note-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(manual:true)=context{
    let entries=query(<aar-note>).map(e=>e.value)
    if entries.len()>0 or (manual and has(s("endnotes"))){
      heading(numbering:none)[Endnotes]
      if program{notice([PAPERS accepts endnotes in the review description; the notes below are retained for checking.])}
      for e in entries{
        block(width:100%,[#metadata(none)#label("aar-note-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if manual{s("endnotes")}
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(t("refs"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:0.5in)}
    else{s("bib_manual")}
  }
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if named and authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let u=unit(a)
      [#a.name#if u.len()>0{[ (#u.join(", "))]}]
    }).join(", "))
    for a in authors.filter(a=>has(a.at("email",default:""))){
      block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))
    }
  }
  notice([PAPERS online individual paper submission: review description up to 1,000 words; public program abstract up to 150 words. Use the software's anonymous review switch to check the description without author identifiers. The PDF is a drafting copy, not an uploaded proposal.])
  if not program{
    if has(s("body")){
      heading[Description for Program Unit Review]
      s("body")
    }
    if has(s("ai-disclosure")){
      heading[AI-generated content disclosure]
      s("ai-disclosure")
    }
    bib()
    if proposal{
      endnotes()
      if has(s("abstract")){notice([The public program abstract is available under Export → Program abstract.])}
    }
  }
  if not proposal{
    if has(s("abstract")){
      heading[Abstract for the online program]
      s("abstract")
    }else if program{
      if has(s("body")){notice([No separate program abstract is entered. The review description remains in the complete draft.])}
    }
  }
  if complete{
    if has(s("figures")){heading(t("figures"));s("figures")}
    if has(s("tables")){heading(t("tables"));s("tables")}
    if named{
      section("funding",t("fund"))
      section("acknowledgements",t("ack"))
    }
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(disclosure){heading(t("coi"));disclosure;parbreak()}
    if has(s("appendix")){
      let material=s("appendix")
      let nodes=material.at("children",default:(material,))
      let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      counter(heading).update(0)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:t("appendix"))
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([#t("appendix") #letter. #h.body]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if cuts.len()==0{heading(t("appendix"))}
          nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
        }
      }
    }
    section("supplementary",t("supp"))
    endnotes()
  }else{
    if program{
      endnotes(manual:false)
      if has(s("endnotes")){notice([Author-entered endnotes remain in Export → Review description.])}
      if has(s("bibliography")) or has(s("bib_manual")){notice([The references remain in the review description and complete draft.])}
      if has(s("body")) or has(s("ai-disclosure")){notice([The review description and any AI disclosure remain in Export → Review description.])}
    }
    if (
      has(s("figures")) or has(s("tables")) or has(s("appendix")) or has(s("supplementary"))
      or (named and (has(s("funding")) or has(s("acknowledgements")) or has(s("competing-interests"))))
      or (not named and has(s("competing-interests-blind")))
    ){notice([Additional draft material is available under Export → Complete checking copy.])}
  }
  if has(g("unit")) or has(g("meeting")) or (named and has(g("presenter"))) or meta.keywords_list.len()>0{
    heading[Submission details (separate website fields)]
    field("Program unit:",g("unit"))
    field("Meeting format:",g("meeting"))
    if named{field("Presenter:",g("presenter"))}
    if meta.keywords_list.len()>0{field("Manuscript keywords:",meta.keywords_list.join("; "))}
  }
}
