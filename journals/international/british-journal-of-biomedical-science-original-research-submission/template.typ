#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"complete")
  let complete=out=="complete"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:if out=="supplement"{"Supplementary material"}else{meta.title},author:if out=="supplement"{()}else{authors.map(a=>a.name)})
  let lead=1.8pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if out in ("manuscript","title","tables","captions") and m("line_numbers",default:true){"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:10pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:lead+10pt,below:lead)
  show heading.where(level:2):h=>text(weight:"regular",style:"italic")[#h.body. ]
  show heading.where(level:3):h=>text(weight:"regular",style:"italic")[#h.body. ]
  show heading.where(level:4):h=>text(weight:"regular",style:"italic")[#h.body. ]
  show heading.where(level:5):h=>text(weight:"regular",style:"italic")[#h.body. ]
  show heading.where(level:6):h=>text(weight:"regular",style:"italic")[#h.body. ]

  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},align:left+top,inset:(x:5pt,y:.9pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if out in ("figures","tables","captions")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let present=m("present_address").split(";").map(str.trim).filter(has).map(x=>x.split("|").map(str.trim))
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:12pt,weight:"bold",hyphenate:false,meta.title))}
    if named{
      block(width:100%,above:8pt,authors.map(a=>{
        let us=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        [#a.name#if us.len()>0{super(us.join(","))}#if a.at("corresponding",default:false){super("*")}#if present.any(x=>x.len()==2 and x.first()==a.name){super("†"+str(authors.position(x=>x==a)+1))}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],a.name);pair([Email],a.at("email",default:""))}
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}}
      for (i,a) in authors.enumerate(){for x in present.filter(x=>x.len()==2 and x.first()==a.name){pair([#super("†"+str(i+1)) Present address],x.at(1))}}
      for x in present.filter(x=>x.len()!=2 or not authors.any(a=>a.name==x.first())){pair([Present address],x.join(" | "))}
      pair([Postal address],m("correspondence_address"));pair([Telephone],m("correspondence_phone"))
      if has(s("contact-details")){s("contact-details");parbreak()}
    }
    pair([Running head],m("running_head"));pair([Word count],m("word_count"));pair([Figures],m("figure_count"));pair([Tables],m("table_count"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let abstract()={
    let rows=(("abstract-introduction",[Introduction]),("abstract-methods",[Materials and Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    pair([Trial registration],m("trial_registration"))
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      let alias=(background:"introduction",introduction:"introduction",methods:"methods","materials and methods":"methods","patients and methods":"methods",results:"results",discussion:"discussion")
      let k=alias.at(l,default:none)
      if k==none{()}else{(k,)}
    }
    let body=s("body")
    let groups=()
    let group=(head:none,items:())
    for n in if has(body){body.at("children",default:(body,))}else{()}{
      if n.func()==heading and n.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        group=(head:n,items:())
      }else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    let method-fields()={
      field([Ethics approval],priv("ethics"),level:2)
      field([Informed consent],priv("consent"),level:2)
    }
    let filled(k)=has(s(k)) or (k=="methods" and (has(priv("ethics")) or has(priv("consent"))))
    let flow(c)=oni-run-in-headings(c,levels:(2,3,4,5,6))
    let print-slot(k,l)={
      heading(numbering:none,l)
      if k=="methods"{method-fields()}
      if has(s(k)){flow(s(k));parbreak()}
    }
    for g in groups{
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
      }
      if g.head!=none and matched.len()==0{
        {show heading.where(level:1):h=>text(weight:"regular",style:"italic")[#h.body. ];oni-run-in-headings(g.head+g.items.join(),levels:(1,2,3,4,5,6))}
      }else{
        if g.head!=none{g.head}
        if "methods" in matched and "methods" not in emitted{method-fields()}
        for k in matched{if k not in emitted and has(s(k)){flow(s(k));parbreak()}}
        flow(g.items.join())
      }
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and filled(k){print-slot(k,l);emitted.push(k)}}
  }
  let plain(c)=if c==none{""}else if c.func()==text{c.at("text",default:"")}else{c.at("children",default:()).map(plain).join(" ")+plain(c.at("body",default:none))}
  let body-content()={
    sections()
    if has(s("limitations")){[#emph[Limitations.] #s("limitations")];parbreak()}
    if has(s("concluding-statement")){
      let v=s("concluding-statement")
      if lower(plain(v)).match(regex("^\\s*this\\s+work\\s+represents\\s+an\\s+advance\\s+in\\s+biomedical\\s+science\\s+because"))==none{[This work represents an advance in biomedical science because ]}
      v;parbreak()
    }
    s("tables");s("figures")
  }
  let summary-table()={
    heading(numbering:none)[Summary table]
    block(width:100%,stroke:.5pt,inset:8pt,breakable:true,{
      strong[What is known about this subject:] ;parbreak()
      if has(s("summary-known")){s("summary-known");parbreak()}
      strong[What this paper adds:] ;parbreak()
      if has(s("summary-adds")){s("summary-adds");parbreak()}
    })
  }
  let statements()={
    if named{field([Acknowledgements],s("acknowledgements"));field([Author contributions],s("author-contributions"))}
    field([Funding],priv("funding"))
    field([Conflict of interest],priv("competing-interests"))
    field([Ethical guidelines for authorship and publishing],priv("ethical-authorship"))
    field([Data availability],priv("data-availability"))
    field([AI disclosure],priv("ai-declaration"))
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<dii-art>])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n is presented after the reference list.])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<dii-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] is presented after the reference list.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<dii-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<inline-body-note>).any(m=>m.value==e.note.location()) and not query(<dii-table-note>).any(m=>m.value.loc==e.note.location()) and (out not in ("tables","figures","captions") or not query(<dii-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("local-table-note").step()
        context{
          let n=counter("local-table-note").get().first()
          [#super(numbering("a",n))#metadata((table:i,mark:numbering("a",n),loc:f.location(),body:f.body))<dii-table-note>]
        }
      };body}
      if note!=none{block(above:lead,note)}
      context for item in query(<dii-table-note>).filter(m=>m.value.table==i){block(width:100%,above:lead,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    for (i,p) in query(<dii-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(above:lead,below:lead,sticky:p.note!=none,p.translated)}
        if p.note!=none{block(above:lead,below:lead,p.note)}
        p.footnotes
      }
    }
  }
  let references()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let supplement()={
    if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      heading(numbering:none)[Supporting Information]
      appendix()
      s("supplement")
      field([Supporting Information captions],s("supplementary-caption"))
    }
  }
  if out=="title"{title()}
  else if out=="contribution"{field([Contribution to the field],s("contribution-to-field"))}
  else if out=="cover"{heading(numbering:none)[Cover letter];if named{s("cover-letter")}}
  else if out in ("figures","tables","captions"){
    capture(body-content(),source-only:true)
    replay(if out=="tables"{table}else{image},legends:out=="captions")
    if out=="captions"{s("figure-legends")}
  }
  else if out=="supplement"{supplement()}
  else{
    title();pagebreak(weak:true)
    abstract();pagebreak(weak:true)
    {show footnote:f=>context [#pdf.artifact([#metadata(f.location())<inline-body-note>]) (#f.body)];capture(body-content())}
    summary-table()
    statements()
    references()
    context if query(<dii-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<dii-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(image)
      if has(s("figure-legends")){s("figure-legends");parbreak()}
    }
    if complete{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
      field([Contribution to the field],s("contribution-to-field"))
      if named{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplementary-caption")){[Supplementary material is supplied separately.];parbreak()}
      if has(s("contribution-to-field")){[Contribution to the field is supplied separately.];parbreak()}
    }
  }
}
