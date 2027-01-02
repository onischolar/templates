#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let mode=g("document_part",d:"main")
  let food=g("target_journal",d:"jms")=="food-biophysics"
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()>0{marked}else if fallback!=none{(fallback,)}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:(amount:15pt,all:false),justify:false)
  set heading(numbering:if food{none}else{"1.1"})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.1pt,justify:false)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:(x:4pt,y:2.5pt))
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.1pt,spacing:3.1pt)
  show footnote.entry:set text(size:7pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.4pt,spacing:3pt)
  set footnote.entry(clearance:18pt,gap:5.75pt,separator:line(length:100%,stroke:.2mm))
  let section(l,v)=if has(v){heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title-front(abstract:false)={
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    let kind=(research:[Research article],review:[Review article]).at(g("article_type",d:"research"),default:[Research article])
    if has(meta.title){
      block(width:100%,text(size:8pt,kind))
      v(8pt)
      align(center,block(sticky:true,text(size:17pt,weight:"regular",meta.title)))
    }
    if named and authors.len()>0{
      v(18pt)
      align(center,block(width:100%,text(size:12pt,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}
      ]).join([, ],last:[ and ]))))
      for (i,u) in orgs.enumerate(){align(center,block(text(size:11pt,[#super(str(i+1)) #u])))}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){align(center,block(text(size:10pt,[#a.name: #a.address])))}
        if has(a.at("email",default:"")){align(center,block(text(size:10pt,[#if a in contacts{[Corresponding author: ]}#a.name: #a.email])))}
        if has(a.at("orcid",default:"")){align(center,block(text(size:10pt,[#a.name, ORCID: #a.orcid])))}
        if has(a.at("present_address",default:"")){block(text(size:8pt,[#a.name, Present address: #a.present_address]))}
        if has(a.at("note",default:"")){block(text(size:8pt,a.note))}
      }
      pair([Correspondence address],g("correspondence_address"))
    }
    if abstract{
      let pieces=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
      if has(s("abstract")) or pieces.any(f=>has(s(f.first()))) or has(s("trial-registration")){
        v(12pt)
        align(center,strong[Abstract])
        if has(s("abstract")){block(inset:(x:24pt),text(size:9pt,s("abstract")))}
        for (k,label) in pieces{if has(s(k)){block(inset:(x:24pt),text(size:9pt,if food{s(k)}else{[#strong(label): #s(k)]}))}}
        if has(s("trial-registration")){block(inset:(x:24pt),text(size:9pt,[#strong[Trial registration:] #s("trial-registration")]))}
      }
      if meta.keywords_list.len()>0{block(inset:(x:24pt),text(size:8pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))}
    }
    v(16pt,weak:true)
  }
  let title-extras()=if named{
    s("contact-details")
    s("title-note")
    section([Acknowledgements],s("acknowledgements"))
    section([Funding],s("funding"))
  }
  let table-body(body)=context{
    let start=here()
    counter("jmsc-table-note").update(0)
    {
      show footnote:f=>{
        counter("jmsc-table-note").step()
        context{
          let mark=numbering("a",counter("jmsc-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jmsc-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<jmsc-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show footnote.entry:e=>context{
    if not query(<jmsc-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  show:oni-figures.with(layout:p=>{
    let cap={p.words;if p.number!=none{block(width:100%,sticky:p.above,text(size:8pt,[#strong(p.number) #p.title]));if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{cap;v(6pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(6pt,weak:true);cap}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:6pt)}
    else{s("bib_manual")}
  }
  let body()={
    let doc=s("body")
    let ai=safe("ai-declaration")
    if not has(doc){section([AI use declaration],ai);return}
    let nodes=doc.at("children",default:(doc,))
    let method=nodes.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and Methods],[Materials and methods]))
    if method!=none and has(ai){
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.at("depth",default:1)==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      section([AI use declaration],ai)
      nodes.slice(stop).join()
    }else{doc;section([AI use declaration],ai)}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let first=if i==0{0}else{cuts.at(i)}
      let last=cuts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(first,last).join()
      }
    }
  }
  let declarations()={
    heading(numbering:none,outlined:false)[Statements and Declarations]
    heading(level:2,numbering:none,outlined:false)[Competing interests]
    if has(safe("competing-interests")){safe("competing-interests")}
    else if named and g("conflict_status",d:"unspecified")=="none"{[The authors declare no competing interests.]}
    if not named{section([Funding],safe("funding"))}
    for (label,k) in (([Author contributions],"author-contributions"),([Ethics approval],"ethics-statement"),([Consent],"consent"),([Data availability],"data-availability"),([Materials availability],"materials-availability"),([Code availability],"code-availability")){section(label,safe(k))}
  }
  let supplement()={
    block(if food{[Food Biophysics]}else{[Journal of Materials Science]})
    heading(numbering:none,outlined:false)[Supplementary information]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplementary")
    section([Supplementary file captions],s("supplementary-caption"))
  }
  if mode=="title-page"{title-front();title-extras();return}
  if mode=="declarations"{title-front();title-extras();declarations();return}
  if mode=="supplement"{title-front();supplement();refs();return}
  if mode=="cover-letter"{title-front();if named{section([Cover letter],s("cover-letter"));section([Suggested reviewers],s("suggested-reviewers"))};return}
  title-front(abstract:true)
  title-extras()
  body()
  s("figures")
  s("tables")
  appendix()
  declarations()
  refs()
  section([Additional figure captions],s("figure-legends"))
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if named{section([Cover letter],s("cover-letter"));section([Suggested reviewers],s("suggested-reviewers"))}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block[Supplementary information is supplied separately.]}
    if named and (has(s("cover-letter")) or has(s("suggested-reviewers"))){block[Cover letter and reviewer suggestions are supplied separately.]}
  }
}
