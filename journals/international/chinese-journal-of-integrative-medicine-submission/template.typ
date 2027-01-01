#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=if m("line_spacing",default:"double")=="word"{8.7pt}else{15.6pt}
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>upper(it)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set text(weight:"bold",size:12pt)
  show figure.caption:set align(center)
  set table(inset:4pt)
  show table:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title()={
    set par(first-line-indent:0pt)
    align(center,block(width:100%,sticky:true,text(size:14pt,weight:"bold",meta.title)))
    if has(m("subtitle")){align(center,text(size:10.5pt,m("subtitle")))}
    if named{
      block(width:100%,align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join(", ")))
      if has(m("author_names_zh")){align(center,m("author_names_zh"))}
    }
    set text(size:10.5pt)
    if has(priv("funding")){pair([Supported by],priv("funding"))}
    if named{
      for (i,u) in orgs.enumerate(){[#(i+1). #u];parbreak()}
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let a=authors.find(a=>has(a.at("email",default:"")));if a!=none{corr=(a,)}}
      for a in corr{pair([Correspondence to],[#a.name#if has(a.at("email",default:"")){[, E-mail: #a.email]}])}
      pair([Address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"));pair([Fax],m("correspondence_fax"))
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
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
  let separate-art(kind)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      pagebreak(weak:true)
      let cap=if x.n!=none or x.title!=none{align(center,strong([#x.supplement #x.n. #if x.title!=none{x.title}]))}
      if kind==table and cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
      if kind==table{table-body(x.body)}else{align(center,x.body)}
      if kind!=table and cap!=none{block(width:100%,above:6pt,cap)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if not only{
          block(width:100%,above:6pt,below:6pt,[#f.supplement #n is supplied separately. #if p.title!=none{p.title}])
        }
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art> #if not only{[Table is supplied separately.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let method-fields()={
    pair([Ethics approval],priv("ethics"));pair([Informed consent],priv("consent"));pair([Trial registration],priv("trial-registration"))
  }
  let main-body()={
    set par(first-line-indent:(amount:2em,all:true))
    let doc=s("body")
    if ("ethics","consent","trial-registration").any(k=>has(priv(k))){
      let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
      let i=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","material and methods","methodology"))
      if i==none{doc;heading[Methods];method-fields()}
      else{
        let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1)
        let end=if n==none{nodes.len()}else{i+1+n}
        nodes.slice(0,end).join();method-fields();nodes.slice(end).join()
      }
    }else{doc}
    s("tables");s("figures")
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    let kind=m("article_type",default:"original")
    let parts=(([Background],s("abstract-background")),([Objective],s("abstract-objectives")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusion],s("abstract-conclusions")))
    if has(s("abstract")) or parts.any(x=>has(x.last())) or has(priv("trial-registration")){
      [*ABSTRACT* #s("abstract") ]
      for (l,v) in parts{if has(v){if kind in ("original","evidence","clinical") and (l!=[Background] or kind=="evidence"){[*#l:* #v ]}else{v;[ ]}}}
      if has(priv("trial-registration")){[(Trial registration No. #priv("trial-registration"))]}
      parbreak()
    }
    if meta.keywords_list.len()>0{pair([KEYWORDS],meta.keywords_list.join(", "))}
  }
  let supplementary()={appendix();field([Supplementary Material],s("supplement"))}
  if out=="title"{title()}
  else if out=="cover"{if named{title();field([Cover letter],s("cover-letter"))}}
  else if out in ("tables","figures"){capture(main-body(),only:true);separate-art(if out=="tables"{table}else{image})}
  else if out=="supplement"{supplementary();refs()}
  else{
    title();abstracts()
    capture(main-body())
    field([Abbreviations],s("abbreviations"))
    field([Conflict of Interest],priv("competing-interests"),level:2)
    field([Author Contributions],priv("author-contributions"),level:2)
    field([Availability of Data],priv("data-availability"),level:2)
    if named or has(priv("funding")){if has(s("acknowledgements")) and named or has(priv("funding")){heading(level:2)[Acknowledgments];if named{s("acknowledgements")};pair([Funding],priv("funding"))}}
    if out!="complete" and (has(s("appendix")) or has(s("supplement"))){[Supplementary material is supplied separately.];parbreak()}
    if out!="complete" and named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    refs()
    field([Figure legends],s("figure-legends"),level:2)
    if out=="complete"{separate-art(table);separate-art(image);supplementary();if named{field([Cover letter],s("cover-letter"))}}
  }
}
