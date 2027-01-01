#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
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
    block(width:100%,sticky:true,text(size:14pt,weight:"bold",meta.title))
    if named{
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let a=authors.find(a=>has(a.at("email",default:"")));if a!=none{corr=(a,)}}
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let ids=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        if ids.len()>0{super(ids.join(","))}
        if a in corr{super("*")}
      }
      if has(s("group-authorship")){[, #s("group-authorship")]}
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{
        pair(if a in corr{[Corresponding author]}else{[Author]},a.name)
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
        if has(a.at("present_address",default:"")){pair([Present address],a.present_address)}
      }
      pair([Postal address],m("correspondence_address"))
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
          if f.kind==image and out=="complete"{oni-figure-layout(p)}
          else{block(width:100%,above:6pt,below:6pt,[#f.supplement #n supplied #if f.kind==table {[at the end of the manuscript]}else{[separately]}.])}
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
  let core()={
    let doc=s("body")
    if has(priv("ai-declaration")){
      let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
      let i=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","material and methods","methodology"))
      if i==none{doc;heading[Methods];pair([AI disclosure],priv("ai-declaration"))}
      else{
        let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1)
        let end=if n==none{nodes.len()}else{i+1+n}
        nodes.slice(0,end).join()
        pair([AI disclosure],priv("ai-declaration"))
        nodes.slice(end).join()
      }
    }else{doc}
    s("tables");s("figures");appendix()
  }
  let kind=m("article_type",default:"Research Article")
  let abs()={
    let groups=(([Background],s("abstract-background")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusions],s("abstract-conclusions")))
    if kind=="Correspondence" and out!="complete"{
      if has(s("abstract")) or has(s("abstract-summary")) or groups.any(x=>has(x.last())) or has(priv("trial-registration")){[Correspondence does not require an abstract; supplied abstract text is retained in the complete copy.];parbreak()}
      if meta.keywords_list.len()>0{[Correspondence does not require keywords; they are retained in the complete copy.];parbreak()}
    }else{
      if has(s("abstract")) or has(s("abstract-summary")) or groups.any(x=>has(x.last())) or has(priv("trial-registration")){
        heading[Abstract]
        s("abstract");parbreak()
        if kind in ("Research Article","Systematic Review"){for (l,v) in groups{pair(l,v)}}else{for (l,v) in groups{if has(v){v;parbreak()}}}
        s("abstract-summary")
        pair([Trial registration],priv("trial-registration"))
      }
      if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    }
  }
  let declarations()={
    heading[Declarations]
    let na=m("not_applicable_declarations").split(regex("\s*;\s*")).map(lower)
    let dec(label,k,val)={
      heading(level:2,numbering:none,label)
      if has(val){val;parbreak()}else if named and k in na{[Not applicable];parbreak()}
    }
    dec([Ethics approval and consent to participate],"ethics",(priv("ethics"),priv("consent")).filter(has).join([ ]))
    dec([Consent for publication],"consent",priv("consent-publication"))
    dec([Availability of data and materials],"data",priv("data-availability"))
    dec([Competing interests],"interests",if has(priv("competing-interests")){priv("competing-interests")}else if named and m("no_competing_interests",default:false){[The authors declare no competing interests.]}else{none})
    dec([Funding],"funding",if has(priv("funding")){priv("funding")}else if named and m("no_funding",default:false){[Not applicable]}else{none})
    dec([Authors’ contributions],"contributions",priv("author-contributions"))
    if named{dec([Acknowledgments],"acknowledgements",(s("acknowledgements"),s("group-members")).filter(has).join([ ]));field([Authors’ information],s("author-information"))}
    else{heading(level:2,numbering:none)[Acknowledgments]}
  }
  if out=="title"{title()}
  else if out in ("figures","tables"){capture(core(),only:true);separate-art(if out=="tables"{table}else{image})}
  else if out=="supplement"{if has(meta.title){block(strong(meta.title))};field([Additional files],s("supplement"));refs()}
  else{
    title()
    abs()
    capture(core())
    field([List of abbreviations],s("abbreviations"))
    declarations()
    if has(s("supplement")) and out!="complete"{[Additional files are supplied separately.];parbreak()}
    refs()
    context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}
    context if has(s("figure-legends")) or query(<export-art>).any(x=>x.value.kind==image){heading[Figure legends];separate-art(image,legends:true);s("figure-legends")}
    if out=="complete"{field([Additional files],s("supplement"))}
  }
}
