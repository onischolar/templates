#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(has).dedup()
  let units=people.map(aff).flatten().dedup()
  let mode=g("output_part",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:4pt,y:3pt))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  let section(k,label,required:false,level:1)=if has(s(k)) or required{heading(level:level,numbering:none,label);if has(s(k)){s(k)}}
  let title()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
  let front()={
    title()
    if people.len()>0{
      block(width:100%,below:6pt,people.map(a=>{
        let marks=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
        [#a.name#if marks!="" or a.at("corresponding",default:false){super(marks+if a.at("corresponding",default:false){"*"}else{""})}]
      }).join(", "))
      for (i,u) in units.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in people{
        if has(a.at("present_address",default:"")){block([#a.name — Present address: #a.present_address])}
        if has(a.at("email",default:"")){block([#if a.at("corresponding",default:false){[Correspondence: ]}#a.name, #link("mailto:"+a.email,a.email)])}
        if has(a.at("orcid",default:"")){block([#a.name — ORCID: #a.orcid])}
      }
    }
    if named{
      for k in ("title-note","author-note") {if has(s(k)){footnote(numbering:_=>"",s(k))}}
      section("acknowledgements",[Acknowledgments])
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:10pt)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:5pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    if named{section("funding",[Funding],level:2);section("author-contributions",[Author contributions],level:2)}
    section(if named{"data-availability"}else{"data-availability-blind"},[Data Availability Statement],required:true,level:2)
    heading(level:2,numbering:none)[Competing Interests]
    let conflict=s(if named{"competing-interests"}else{"competing-interests-blind"})
    if has(conflict){conflict}else if g("no_competing_interests",d:false){[The authors declare no competing interests.]}
    section(if named{"ethics"}else{"ethics-blind"},[Ethics approval and consent to participate],level:2)
    section(if named{"consent-publication"}else{"consent-publication-blind"},[Consent for publication],level:2)
  }
  if mode=="supplement"{
    title();heading(numbering:none)[Supplementary Information]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    s("supplementary");refs()
  }else{
    front()
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
    s("body");s("tables");s("figures");section("figure-legends",[Additional figure legends]);appendix()
    declarations()
    refs()
    section("supplementary-description",[Supplementary Information])
    if mode=="complete" and has(s("supplementary")){
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("supplementary")
    }
    else if has(s("supplementary")){block([Supplementary information is submitted separately.])}
  }
}
