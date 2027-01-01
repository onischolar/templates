#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading.where(level:1):set heading(numbering:"1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show figure.caption:set par(leading:lead,justify:false)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:e=>context if not query(<cjt-table-note>).any(x=>x.value.loc==e.note.location()){e}
  let capture-tables(doc)={
    show figure.where(kind:table):f=>context {
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      pdf.artifact([#metadata((n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<cjt-table>])
      block[Table #n appears after References.]
    }
    show table:t=>pdf.artifact([#metadata((n:none,body:t,title:none,translated:none,note:none,footnotes:none))<cjt-table>#block[Unnumbered table appears after References.]])
    doc
  }
  let replay-tables()=context for (i,p) in query(<cjt-table>).map(m=>m.value).enumerate(){
    if p.title!=none{block(width:100%,sticky:true,[Table #p.n. #p.title])}
    if p.translated!=none{block(width:100%,sticky:true,p.translated)}
    counter("cjt-note").update(0)
    {
      show footnote:f=>{
        counter("cjt-note").step()
        context {
          let mark=numbering("a",counter("cjt-note").get().first())
          [#super(mark)#metadata((loc:f.location(),table:i,mark:mark,body:f.body))<cjt-table-note>]
        }
      }
      p.body
    }
    if p.note!=none{block(p.note)}
    context for item in query(<cjt-table-note>).filter(m=>m.value.table==i){
      block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])
    }
    p.footnotes
    parbreak()
  }
  show table.cell:set par(leading:lead,spacing:0pt)
  set math.equation(numbering:"(1)")
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let signatures()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a in c{super("*")}]).join([, ]);parbreak()
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    for a in authors{
      if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}
      if has(a.at("email",default:"")){field(if a in c{[Corresponding author (#a.name):]}else{[#a.name:]},a.email)}
      if has(a.at("orcid",default:"")){field([ORCID (#a.name):],a.orcid)}
    }
    field([Corresponding postal address:],m("correspondence_address"))
  }
  let abstract()={
    let parts=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts{field([#label:],s(k))}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let source=s("appendix")
    let nodes=source.at("children",default:(source,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let letter=numbering("A",i+1)
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):set heading(numbering:n=>[Appendix #letter])
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading[Additional material]}
        nodes.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  title()
  if mode=="cover-letter"{if named{signatures();part("cover-letter",[Cover letter])}}
  else if mode=="supplement"{signatures();part("supplementary",[Supplementary material]);refs()}
  else{
    signatures()
    if has(s("abbreviations")){[Abbreviations#footnote([#s("abbreviations")])] ;parbreak()}
    abstract()
    if has(s("nomenclature")){pagebreak(weak:true);part("nomenclature",[Nomenclature])}
    capture-tables({s("body");s("tables");s("figures")})
    if named{part("acknowledgements",[Acknowledgements]);part("author-contributions",[CRediT authorship contribution statement]);part("funding",[Funding])}
    statement("ethics",[Ethical statement]);statement("consent",[Consent])
    if has(safe("conflict-of-interest")){statement("conflict-of-interest",[Declaration of interests])}
    else if m("conflict_status")=="none"{heading(numbering:none,[Declaration of interests]);[Declarations of interest: none];parbreak()}
    statement("data-availability",[Data availability]);statement("ai-disclosure",[AI disclosure])
    if has(s("supplementary")) and mode=="main"{[Supplementary material is supplied separately.];parbreak()}
    refs()
    appendix()
    replay-tables()
    part("figure-legends",[Figure legends])
    if mode=="complete"{part("supplementary",[Supplementary material]);if named{part("cover-letter",[Cover letter])}}
  }
}
