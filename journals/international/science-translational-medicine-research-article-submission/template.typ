#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"manuscript")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let addr=m("present_address").split(regex("\\s*;\\s*")).map(x=>x.split(regex("\\s*\\|\\s*"))).filter(x=>x.len()>1 and x.at(0)!="" and x.at(1)!="")
  let address(a)=addr.filter(x=>x.at(0)==a.name).map(x=>x.slice(1).join("|"))
  let unmatched=addr.filter(x=>not authors.any(a=>a.name==x.at(0)))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()={
    if has(meta.title){block(width:100%,sticky:true,[*Title:* #meta.title])}
    pair([One Sentence Summary],s("one-sentence-summary"))
    if named{
      if authors.len()>0{
        [*Authors:* #authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])];parbreak()
      }
      if orgs.len()>0{[*Affiliations:*];parbreak()}
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      for a in authors{for v in address(a){pair([Present address],[#a.name — #v])}}
      for x in unmatched{pair([Present address],x.join(" — "))}
      pair([Collaborating group],m("group_author"))
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
    pair([Word count],m("word_count"))
  }
  let abstracts()={
    field([Abstract],s("abstract"))
    pair([Trial registration],m("trial_registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-content()={
    let ordered=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("methods",[Materials and Methods]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let label=lower(h.body.at("text",default:""))
      if label in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let aliases=(background:"introduction","materials and methods":"methods","patients and methods":"methods","subjects, materials and methods":"methods")
      let k=aliases.at(label,default:label)
      if k in keys{(k,)}else{()}
    }
    let method-start(items:())={
      if not items.any(n=>n.func()==heading and lower(n.body.at("text",default:""))=="experimental design"){field([Experimental Design],s("experimental-design"),level:2)}
      field([Ethics approval],priv("ethics"),level:2)
    }
    let method-end(items:())=if not items.any(n=>n.func()==heading and lower(n.body.at("text",default:""))=="statistical analysis"){field([Statistical Analysis],s("statistical-analysis"),level:2)}
    let method-items(items)={
      let emitted=()
      for n in items{
        n
        if n.func()==heading{
          let k=( "experimental design":"experimental-design","statistical analysis":"statistical-analysis").at(lower(n.body.at("text",default:"")),default:none)
          if k!=none and k not in emitted and has(s(k)){s(k);parbreak();emitted.push(k)}
        }
      }
    }
    let filled(k)=has(s(k)) or (k=="methods" and (has(priv("ethics")) or has(s("experimental-design")) or has(s("statistical-analysis"))))
    let print-slot(k,l)={heading(l);if k=="methods"{method-start()};if has(s(k)){s(k);parbreak()};if k=="methods"{method-end()}}
    let doc=s("body")
    let groups=()
    let g=(head:none,items:())
    for n in if has(doc){doc.at("children",default:(doc,))}else{()}{
      if n.func()==heading and n.depth==1{
        if g.head!=none or g.items.len()>0{groups.push(g)}
        g=(head:n,items:())
      }else{g.items.push(n)}
    }
    if g.head!=none or g.items.len()>0{groups.push(g)}
    let known=groups.filter(g=>match-head(g.head).len()>0).sorted(key:g=>calc.min(..match-head(g.head).map(k=>keys.position(x=>x==k))))
    let cursor=0
    let rebuilt=()
    for g in groups{if match-head(g.head).len()>0{rebuilt.push(known.at(cursor));cursor+=1}else{rebuilt.push(g)}}
    groups=rebuilt
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){
          if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}
        }
      }
      if g.head!=none{g.head}
      if "methods" in matched and "methods" not in emitted{method-start(items:g.items)}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      if "methods" in matched{method-items(g.items)}else{g.items.join()}
      if "methods" in matched and "methods" not in emitted{method-end(items:g.items)}
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l)}}
    s("tables");s("figures")
  }
  let statements()={
    if named{field([Author contributions],s("author-contributions"));field([CRediT authorship contribution statement],s("credit"))}
    let fund=if has(priv("funding")){priv("funding")}else if m("funding_status")=="none"{[This research received no specific grant from any funding agency.]}
    let conflict=if has(priv("competing-interests")){priv("competing-interests")}else if m("conflict_status")=="none"{[The authors declare no competing interests.]}
    field([Funding],fund)
    field([Declaration of competing interest],conflict)
    field([Patient consent for publication],priv("patient-consent"))
    field([Data availability statement],priv("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the writing process],priv("ai-declaration"))
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<stm-art>])
  }
  let destination(k)=[is presented after the reference list.]
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<stm-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<stm-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<stm-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","legends") or not query(<stm-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<stm-table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<stm-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false,caption-only:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<stm-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table and not caption-only or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let references()=if has(s("bibliography")){heading[References and Notes];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    let items=a.at("children",default:(a,))
    let cuts=items.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    let starts=if cuts.len()==0{(0,)}else{cuts}
    if cuts.len()>0 and cuts.first()>0{items.slice(0,cuts.first()).join()}
    for (i,from) in starts.enumerate(){
      let to=starts.at(i+1,default:items.len())
      let letter=numbering("A",i+1)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:n=>letter+"."+str(n))
      set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
      if items.at(from).func()!=heading or items.at(from).depth!=1{heading[Additional material]}
      items.slice(from,to).join()
    }
  }
  let supplement()=if has(s("supplement")){
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplement"))
  }
  if out=="title"{title()}
  else if out=="cover"{if named{field([Cover letter],s("cover-letter"))}else{heading[Cover letter]}}
  else if out in ("figures","tables","legends"){
    capture(body-content(),source-only:true)
    if out=="tables"{replay(table)}else{replay(image,legends:out=="legends");s("figure-legends")}
  }
  else if out=="supplement"{field([Supplementary Materials],s("supplement-list"));appendix();supplement()}
  else{
    title()
    abstracts()
    if has(s("body")) or ("introduction","results","discussion","methods").any(k=>has(s(k))){heading[Main Text]}
    capture(body-content())
    references()
    if named{field([Acknowledgements],s("acknowledgements"))}
    statements()
    context if query(<stm-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);replay(image);s("figure-legends");parbreak()
    }
    context if query(<stm-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    field([Supplementary Materials],s("supplement-list"))
    if complete{
      if has(s("appendix")){pagebreak(weak:true);appendix()}
      if has(s("supplement")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("appendix")) or has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.]}
    }
  }
}
