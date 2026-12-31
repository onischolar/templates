#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let head(label,v)={if has(v){heading(numbering:none,label);v}}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let institutions=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Source Sans 3","Source Sans Pro")+latin-sans,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:5pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:13pt,below:9pt,sticky:true)
  show heading.where(level:1):set text(size:14.4pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:10pt,style:"italic")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{link(r.target,[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])}
    else if e!=none and e.func()==heading and e.numbering==none and r.supplement==auto{link(r.target,e.body)}
    else{r}
  }
  set figure(gap:6pt)
  set figure.caption(separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:bottom)
  set table(inset:3pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(9).map(v=>v.join("")).join(sym.zws)
  let note-counter=counter("jasss-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    note-counter.step()
    context {
      let i=note-counter.get().first()
      [#metadata((index:i,body:n.body))<jasss-note>#link(label("jasss-note-"+str(i)),super(str(i)))]
    }
  }
  let endnotes()=context{
    let notes=query(<jasss-note>).map(x=>x.value)
    if notes.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for n in notes{
        block(width:100%,[#metadata(none)#label("jasss-note-"+str(n.index)) #n.index. #n.body])
      }
      s("notes")
    }
  }
  block(width:100%,inset:(left:56mm),above:0pt,below:10pt,{
    set par(justify:false)
    block(above:0pt,below:10pt,text(size:17.2pt,weight:"bold",meta.title))
    if named{
      block(above:4pt,text(size:12pt,weight:"bold",authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(institutions.position(v=>v==u)+1)).join(","))}
      ]).join(", ")))
      for (i,u) in institutions.enumerate(){block(text(size:8pt,style:"italic",[#super(str(i+1)) #u]))}
      for a in authors{
        let mail=a.at("email",default:"")
        if has(mail){block(text(size:8pt,[#if a.at("corresponding",default:false){[Correspondence should be addressed to ]}else{[#a.name: ]}#mail]))}
        for v in (a.at("address",default:""),a.at("orcid",default:""),a.at("present_address",default:""),a.at("note",default:"")){if has(v){block(text(size:8pt,[#a.name: #v]))}}
      }
    }else{block(emph([\[Anonymised review copy\]]))}
  })
  if has(s("abstract")){block(above:15pt,below:14pt,[*Abstract:* #s("abstract")])}
  if meta.keywords_list.len()>0{block(above:8pt,below:14pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  let numbered(body)={
    let nodes=body.at("children",default:(body,))
    let groups=nodes.fold(((),),(r,n)=>if n.func()==parbreak{r+((),)}else{r.slice(0,-1)+(r.last()+(n,),)})
    let section=0
    let paragraph=0
    for group in groups {
      let first=group.find(n=>n.func()==heading and n.depth==1)
      if first!=none{section+=1;paragraph=0}
      let prose=group.any(n=>n.func() in (text,link,ref,emph,strong) and not (n.func()==text and not has(n.at("text",default:""))))
      if first==none and prose and not group.any(n=>n.func()==heading){
        if section==0 {section=1}
        paragraph+=1
        box(width:0pt,move(dx:-28pt,box(width:18pt,align(right,strong([#section.#paragraph])))))
      }
      group.join()
      parbreak()
    }
  }
  numbered(slots.body)
  s("tables");s("figures")
  if named{
    head([Acknowledgements],s("acknowledgements"))
    head([Funding],s("funding"))
    head([Author contributions],s("author-contributions"))
    s("author-note")
  }
  head([Data availability statement],safe("data-availability"))
  head([Competing interests],safe("competing-interests"))
  head([AI declaration],s("ai-declaration"))
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>numbering("(A1)",calc.max(1,counter(heading).get().first()),n))
    show heading.where(level:1):h=>context{
      let n=counter(heading).at(h.location())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(sticky:true,above:13pt,below:9pt,strong([Appendix #numbering("A",n.first()): #h.body]))
    }
    s("appendix")
  }
  head([Supplementary material],s("supplementary"))
  endnotes()
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
}
