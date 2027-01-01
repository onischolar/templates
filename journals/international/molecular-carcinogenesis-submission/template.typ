#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"initial")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show table:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title()={
    block(strong(m("article_type",default:"Research Paper")))
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    if named{
      let chosen=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
        let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        if us.len()>0{super(us.join(","))}
        if a.at("corresponding",default:false) or chosen.len()==0 and a==fallback{super("*")}
      }
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let fallback=authors.find(a=>has(a.at("email",default:"")));if fallback!=none{corr=(fallback,)}}
      for a in corr{
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      pair([Fax],m("correspondence_fax"))
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])}}
      pair([Present address],m("present_address"))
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
          let mark=numbering("*",counter("export-table-note").get().first())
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
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if not only{
          if f.kind==image and out in ("initial","complete"){oni-figure-layout(p)}
          else{block(width:100%,above:6pt,below:6pt,[#f.supplement #n supplied #if f.kind==table and out!="revision"{[at the end of the manuscript]}else{[separately]}.])}
        }
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art> #if not only{[Table supplied #if out=="revision"{[separately]}else{[at the end of the manuscript]}.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let core()={s("body");s("tables");s("figures");appendix()}
  let metadata-page()={
    field([Grant support],priv("funding"))
    field([Abbreviations],s("abbreviations"))
    pair([Abbreviated title],m("running_title"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let abs()={
    let items=(( [Introduction],s("abstract-objectives")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusion],s("abstract-conclusions")))
    if has(s("abstract")) or items.any(x=>has(x.last())){
      heading[Abstract]
      s("abstract");parbreak()
      for (l,v) in items{pair(l,v)}
    }
    field([Practitioner Points],s("practitioner-points"))
  }
  if out=="title"{title();pagebreak(weak:true);metadata-page()}
  else if out in ("figures","legends","tables"){capture(core(),only:true);separate-art(if out=="tables"{table}else{image},legends:out=="legends");if out=="legends"{s("figure-legends")}}
  else if out=="supplement"{if has(meta.title){block(strong(meta.title))};field([Supporting Information],s("supplement"));refs()}
  else{
    title()
    pagebreak(weak:true)
    metadata-page()
    abs()
    capture(core())
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([Ethics statement],priv("ethics"))
    field([Author contributions],priv("author-contributions"))
    field([Conflict of interest],priv("competing-interests"))
    field([Data availability statement],priv("data-availability"))
    field([AI disclosure],priv("ai-declaration"))
    if has(s("supplement")) and out!="complete"{[Supporting information is supplied separately.];parbreak()}
    refs()
    if out!="revision"{context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}}
    context if has(s("figure-legends")) or query(<export-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading[Figure legends];separate-art(image,legends:true);s("figure-legends")}
    if out=="complete"{field([Supporting Information],s("supplement"))}
  }
}
