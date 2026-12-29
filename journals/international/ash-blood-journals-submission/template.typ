#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","code-availability","conflict-of-interest","funding","ethical-statement","ai-disclosure"){k+"-blind"}else{k},default:none)
  let m(k,default:"")={
    let x=meta.at(k,default:default)
    if x==none{default}else{x}
  }
  let journal=m("journal",default:"Blood")
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(sticky:true,above:15.6pt,below:15.6pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  show footnote.entry:e=>context if not query(<ash-inline-note>).any(q=>q.value==e.note.location()) and not query(<ash-table-note>).any(q=>q.value.loc==e.note.location()){e}
  let capture(content,inline-notes:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{f}else{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ash-item>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<ash-item>])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:none))<ash-item>])
    if inline-notes{
      show footnote:f=>context{[#metadata(f.location())<ash-inline-note> (#f.body)]}
      content
    }else{content}
  }
  let table-content(item,i)={
    counter("ash-table-note-local").update(0)
    {show footnote:f=>context{
      counter("ash-table-note-local").step()
      context{
        let mark=numbering("*",counter("ash-table-note-local").get().first())
        [#super(mark)#metadata((i:i,mark:mark,loc:f.location(),body:f.body))<ash-table-note>]
      }
    }
    item.body}
    if has(item.note){block(item.note)}
    if has(item.translated){block(item.translated)}
    item.footnotes
    context for n in query(<ash-table-note>).filter(q=>q.value.i==i){block(width:100%,above:4pt,[#super(n.value.mark) #n.value.body])}
  }
  let replay(kind,legends:false)=context{
    for (i,item) in query(<ash-item>).map(q=>q.value).filter(v=>v.kind==kind).enumerate(){
      if kind==table{
        if has(item.n) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:true,[#if has(item.n){[#item.supplement #item.n. ]}#item.title])}
        table-content(item,i)
      }else if legends{
        if has(item.n) or has(item.title){block(width:100%,above:8pt,below:6pt,[#strong([#if has(item.n){[#item.supplement #item.n. ]}#item.title])])}
        if has(item.translated){block(item.translated)}
        if has(item.note){block(item.note)}
        item.footnotes
      }else{
        if has(item.n){block(width:100%,above:6pt,[#item.supplement #item.n])}
        align(center,item.body)
      }
    }
  }
  if has(m("title")) or authors.len()>0{
    if has(m("title")){block(width:100%,below:15.6pt,strong(m("title")))}
    field("Article type:",m("article_type"))
    if not blind{
      if authors.len()>0{
        block(width:100%,below:15.6pt,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>str(orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}]
        }).join([, ],last:[, and ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1))#u])}
      field("Running title:",m("running_title"))
      if has(s("equal-contribution")){s("equal-contribution")}
      for a in contacts{
        let i=authors.position(x=>x==a)
        let addr=m("correspondence_address")
        let bits=(a.at("name",default:""),if has(addr){addr}else{units.at(i).join(", ")}).filter(has)
        field("Corresponding author:",[#bits.join(", ")#if has(a.at("email",default:"")){[. Email: #a.email]}])
      }
      if contacts.len()==0{field("Corresponding author:",m("correspondence_address"))}
      field("Data Sharing Statement:",s("data-availability"))
      field("Scientific category:",m("research_field"))
      field("Correspondence phone:",m("correspondence_phone"))
      field("Correspondence fax:",m("correspondence_fax"))
      field("Prior presentation:",m("presentation"))
      field("Word count:",m("total_word_count"))
      field("Abstract word count:",m("abstract_word_count"))
      field("Number of figures and tables:",m("figure_table_count"))
      field("Number of references:",m("reference_count"))
      field("Other notes:",m("disclaimers"))
    }
  }
  let keys=("abstract-background","abstract-methods","abstract-results","abstract-conclusions")
  let labels=("Background:","Methods:","Results:","Conclusions:")
  let abs=has(s("abstract")) or keys.any(k=>has(s(k)))
  let kw=m("keywords_list",default:())
  if (has(m("title")) or authors.len()>0) and (abs or kw.len()>0 or has(s("body"))){pagebreak(weak:true)}
  if has(s("key-points")){block(sticky:true,strong([Key Points]));s("key-points")}
  if abs{
    block(sticky:true,strong([Abstract]))
    if has(s("abstract")){s("abstract")}
    if journal=="Blood Advances"{
      for (i,k) in keys.enumerate(){if has(s(k)){field(labels.at(i),s(k))}}
    }else{
      for k in keys{if has(s(k)){s(k)}}
    }
  }
  if kw.len()>0{field("Keywords:",kw.join(", "))}
  if has(s("body")){
    set par(spacing:24.6pt)
    show heading:set block(above:31pt,below:15.6pt)
    capture(s("body"),inline-notes:true)
  }
  if blind and has(s("data-availability")){heading(numbering:none,[Data Sharing Statement]);s("data-availability")}
  if has(s("code-availability")){heading(numbering:none,[Code Availability]);s("code-availability")}
  if not blind{
    if has(s("acknowledgements")) or has(s("funding")) or has(s("ai-disclosure")){
      heading(numbering:none,[Acknowledgments])
      if has(s("acknowledgements")){s("acknowledgements")}
      field("Funding:",s("funding"))
      field("AI disclosure:",s("ai-disclosure"))
    }
    if has(s("author-contributions")){heading(numbering:none,[Authorship Contributions]);s("author-contributions")}
    if has(s("conflict-of-interest")){heading(numbering:none,[Conflict of Interest Disclosures]);s("conflict-of-interest")}
    if has(s("ethical-statement")){heading(numbering:none,[Ethical Statement]);s("ethical-statement")}
  }
  if blind{
    if has(s("funding")){field("Funding:",s("funding"))}
    if has(s("ai-disclosure")){field("AI disclosure:",s("ai-disclosure"))}
    if has(s("conflict-of-interest")){heading(numbering:none,[Conflict of Interest Disclosures]);s("conflict-of-interest")}
    if has(s("ethical-statement")){heading(numbering:none,[Ethical Statement]);s("ethical-statement")}
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  capture(s("tables"));capture(s("figures"))
  context if query(<ash-item>).any(q=>q.value.kind==table){
    heading(numbering:none,[Tables]);replay(table)
  }
  context if has(s("figure-legends")) or query(<ash-item>).any(q=>q.value.kind==image){
    heading(numbering:none,[Figure Legends]);replay(image,legends:true);s("figure-legends")
  }
  context if query(<ash-item>).any(q=>q.value.kind==image){
    heading(numbering:none,[Figures]);replay(image)
  }
  if has(s("graphical-abstract")){
    heading(numbering:none,[Visual Abstract])
    {show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}
  }
  if has(s("appendix")){
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("supplementary")){
    pagebreak(weak:true)
    heading(numbering:none,[Supplemental Data])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplemental Figure],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[Supplemental Table],numbering:"1")
    s("supplementary")
  }
}
