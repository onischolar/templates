#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",d:"complete")
  let lead=8.7pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(inset:(x:5pt,y:5pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ],position:top)
  show footnote:f=>h(0.25em)+[(#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:none
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    let equal=m("equal_contributors").split(";")
    let deceased=m("deceased_authors").split(";")
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("§")}#if a.name in equal{super("*")}#if a.name in deceased{super("^")}]).join([, ]);parbreak()}
    field([Study group],m("study_group"))
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("email",default:"")){field([#a.name.split(" ").filter(x=>x!="").map(x=>x.first()).join()],a.email)}
      if has(a.at("present_address",default:"")){field([Present address (#a.name)],a.present_address)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([§ Correspondence],a.name)}
    field([Correspondence address],m("correspondence_address"));field([Telephone],m("correspondence_phone"))
    if authors.any(a=>a.name in equal){text("Equal contribution (*)");parbreak()}
    if authors.any(a=>a.name in deceased){text("Deceased (^)");parbreak()}
  }
  let details()={title();signatures()}
  let abstract()={
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
    let pairs=(("abstract-introduction",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in pairs{if k!="abstract-discussion" or m("article_type",d:"original")=="review"{field(l,s(k))}else if has(s(k)){s(k);parbreak()}}
    }
  }
  let method-statements()={
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent")){field([Informed consent],safe("consent"))}

  }
  let declarations()={
    if has(safe("conflict-of-interest")){heading(numbering:none,[Competing interests]);safe("conflict-of-interest");parbreak()}
    if named{part("author-contributions",[Authors' contributions]);part("acknowledgements",[Acknowledgements])}
    if has(safe("funding")){heading(numbering:none,[Funding]);safe("funding");parbreak()}
    if has(safe("data-availability")){heading(numbering:none,[Data availability statement]);safe("data-availability");parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jias-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[follows in the tables section.]}else{[supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jias-art> #if not only and markers{[Unnumbered table follows in the tables section.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jias-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jias-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jias-note").update(0)
      {
        show footnote:f=>{counter("jias-note").step();context{let n=("†","‡","§","¶").at(calc.rem(counter("jias-note").get().first()-1,4))*(calc.floor((counter("jias-note").get().first()-1)/4)+1);[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jias-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jias-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let noted-table(t, key) = {
    let ncounter = counter("jias-inline-note-" + key)
    {
      show footnote: f => {
        ncounter.step()
        context {
          let n=ncounter.get().first(); let mark=("†","‡","§","¶").at(calc.rem(n - 1,4))*(calc.floor((n - 1)/4)+1)
          [#super(mark)#metadata((key: key, mark: mark, body: f.body))<jias-inline-note>]
        }
      }
      t
    }
    context for note in query(<jias-inline-note>).filter(x => x.value.key == key) {
      block(width: 100%, [#super(note.value.mark) #note.value.body])
    }
  }
  let alt-layout(p, key: "default")=if p.kind==table {
    p.words; p.captions
    noted-table(p.body, key)
    if p.note != none { block(above: 0.35em, p.note) }
    p.footnotes
  } else if p.kind!=image {oni-figure-layout(p)} else {
    p.captions
    p.body
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  // Native bare tables are produced inside engine contexts. Capture only the source table,
  // then render the untouched table immediately after its source segment.
  let noted-doc(v, key) = if v != none {
    for (i,e) in v.at("children", default: (v,)).enumerate() {
      let segment = key + "-" + str(i)
      {
        {
          show figure.where(kind: table): f => context {
            let p = oni-parts(f)
            pdf.artifact([#metadata((segment: segment, parts: p, body: f.body))<jias-native-table>])
          }
          show table: t => pdf.artifact([#metadata((segment: segment, parts: none, body: t))<jias-native-table>])
          e
        }
        context for (j,item) in query(<jias-native-table>).filter(x => x.value.segment == segment).enumerate() {
          let v = item.value
          let table-key = segment + "-" + str(j)
          if v.parts == none { noted-table(v.body, table-key) } else { alt-layout(v.parts, key: table-key) }
        }
      }
    }
  }
  let sections(only:false)={
    let doc=s("body")
    let body=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=body.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
    if only{capture(body.join(),only:true)}
    else if methods!=none{
      let cut=range(methods+1,body.len()).find(i=>body.at(i).func()==heading and body.at(i).depth==1)
      let cut=if cut==none{body.len()}else{cut}
      noted-doc(body.slice(0,cut).join(),"body1");method-statements();noted-doc(body.slice(cut).join(),"body2")
    }else{noted-doc(body.join(),"body");method-statements()}
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=has(s("supplementary"))
  let supplement()={
    set heading(numbering:none)
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    let count=calc.max(1,cuts.len())
    for i in range(count){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):e=>block(sticky:true,strong([Appendix #letter#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
    parbreak()
  }
  if mode in ("tables","figures"){
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect()
    if mode=="tables"{replay(table)}else{replay(image,graphics:true)}
  }else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
  else if mode=="title"{details()}
  else if mode=="appendix"{title();appendix()}
  else if mode=="supplement"{title();supplement()}
  else{
    details();abstract();sections()
    noted-doc(s("tables"),"tables");noted-doc(s("figures"),"figures");part("figure-legends",[Figure legends])
    declarations();refs()
    if mode=="complete"{appendix();if supplied{pagebreak(weak:true);supplement()};if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
    else {if has(s("appendix")){if m("article_type",d:"original")=="brief"{[Appendices are not accepted in short reports.]}else{[Appendices are supplied separately.]};parbreak()};if supplied{if m("article_type",d:"original")=="brief"{[Supporting information is not accepted in short reports.]}else{[Supporting information is supplied separately.]};parbreak()};if named and (has(s("cover-letter")) or has(s("review-response"))){[Cover letter and response are supplied separately.];parbreak()}}
  }
}
