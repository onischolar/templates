#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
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
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show table:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let conflict()=if has(priv("competing-interests")){priv("competing-interests")}else if named and m("no_competing_interests",default:false){[None]}
  let title(article:true)={
    block(width:100%,sticky:true,text(size:14pt,weight:"bold",meta.title))
    pair([Article type],m("article_type",default:"Research Article"))
    if named{
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let a=authors.find(a=>has(a.at("email",default:"")));if a!=none{corr=(a,)}}
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let ids=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        if ids.len()>0{super(ids.join(","))}
        if a in corr{super("*")}
        if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
      }
      if has(s("group-authorship")){[, #s("group-authorship")]}
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in corr{pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      pair([Postal address],m("correspondence_address"))
      if has(s("authors-note")){s("authors-note");parbreak()}
      pair([Declarations of interest],conflict())
    }
    if not named and has(priv("competing-interests")){pair([Declarations of interest],priv("competing-interests"))}
    if article and has(s("abbreviations")){footnote([Abbreviations: #s("abbreviations")])}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,caption:none)=context {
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
    if caption!=none{block(width:100%,above:5pt,caption)}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    table-body(p.body,caption:p.captions)
    if p.note!=none{block(width:100%,above:4pt,p.note)}
  }else{oni-figure-layout(p)})
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{if kind==table{table-body(x.body,caption:caption)}else{align(center,x.body)}}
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
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let nodes=doc.at("children",default:(doc,))
    let cuts=nodes.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    let starts=if cuts.len()==0{(0,)}else{cuts}
    if cuts.len()>0 and cuts.first()>0{nodes.slice(0,cuts.first()).join()}
    for (i,from) in starts.enumerate(){
      let to=starts.at(i+1,default:nodes.len())
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
      set figure(numbering:n=>letter+"."+str(n))
      set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
      if nodes.at(from).func()!=heading or nodes.at(from).depth!=1{heading[Appendix]}
      nodes.slice(from,to).join()
    }
  }
  let core()={s("body");s("tables");s("figures");appendix()}
  let abs()={
    let pairs=(([Objective],s("abstract-objectives")),([Materials],s("abstract-materials")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusions],s("abstract-conclusions")),([Significance],s("abstract-significance")),([Limitations],s("abstract-limitations")),([Suggestions for Further Research],s("abstract-future-research")))
    if has(s("abstract")) or pairs.any(x=>has(x.last())){
      heading(numbering:none)[Abstract];s("abstract");parbreak()
      for (l,v) in pairs{pair(l,v)}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let decl()={
    field([Ethical considerations],priv("ethics"))
    field([Descendant community consultation],priv("descendant-consultation"))
    field([Consent],priv("consent"))
    field([Funding],if has(priv("funding")){priv("funding")}else if named and m("no_funding",default:false){[No specific funding was received.]}else{none})
    field([Author contributions],priv("author-contributions"))
    field([Data availability],priv("data-availability"))
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],priv("ai-declaration"))
  }
  if out=="title"{title(article:false)}
  else if out=="declaration"{if named{title(article:false);field([Detailed disclosure],s("detailed-disclosure"))}}
  else if out=="cover"{if named{title(article:false);field([Cover letter],s("cover-letter"));field([Ethical considerations],priv("ethics"));field([Descendant community consultation],priv("descendant-consultation"))}}
  else if out=="figures" or out=="tables"{capture(core(),only:true);separate-art(if out=="tables"{table}else{image})}
  else if out=="supplement"{field([Supplementary material],s("supplement"));refs()}
  else if out=="highlights"{field([Highlights],s("highlights"))}
  else if out=="graphical"{show figure:f=>f.body;s("graphical-abstract")}
  else{
    title()
    abs()
    core()
    field([Additional figure legends],s("figure-legends"))
    decl()
    if out!="complete"{
      if has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
      if named and has(s("detailed-disclosure")){[Detailed declaration of interest is supplied separately.];parbreak()}
    }
    refs()
    if out=="complete"{
      field([Supplementary material],s("supplement"))
      field([Highlights],s("highlights"))
      field([Graphical abstract],s("graphical-abstract"))
      if named{field([Cover letter],s("cover-letter"));field([Detailed disclosure],s("detailed-disclosure"))}
    }
  }
}
