#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:1cm))
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=if m("line_spacing",default:"1.5")=="2"{15.6pt}else{8.7pt}
  let kind=m("article_type",default:"original")
  let short=kind in ("letter","correspondence")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if m("line_numbers",default:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(font:("Times New Roman",)+latin-serif,style:"italic",weight:"regular")
  show heading.where(level:1):h=>upper(h)
  set table(inset:5pt,align:left+top,fill:none)
  show table:set text(weight:"regular")
  show table.header:set text(weight:"regular")
  show table.cell:set text(weight:"regular")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:3pt,first-line-indent:0pt)
  show quote:set text(size:11pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<ijtld-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<ijtld-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<ijtld-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){parbreak();[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let details()={
    set par.line(numbering:none)
    title()
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Correspondence address:],m("correspondence_address"))
      field([Telephone:],m("telephone"))
      field([Group authorship:],m("group_name"))
    }
    field([Article type:],(original:"Original Article",review:"Review",minireview:"Minireview",letter:"Letter",correspondence:"Correspondence",editorial:"Editorial").at(kind))
    field([Running head:],m("short_title"))
    for (k,l) in (("abstract_word_count",[Summary word count:]),("word_count",[Text word count:]),("reference_count",[References:]),("table_count",[Tables:]),("figure_count",[Figures:])){field(l,m(k))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    let have=has(s("abstract")) or parts.any(p=>has(s(p.first()))) or has(s("abstract-fr"))
    if have{
      if not short or mode=="complete"{
        heading(numbering:none,[Summary])
        s("abstract");parbreak()
        for (k,l) in parts{if has(s(k)){field([#l:],s(k))}}
        if has(s("abstract-fr")){heading(numbering:none,[Résumé]);{set text(lang:"fr");s("abstract-fr")}}
      }else{[This article type has no summary. View the complete manuscript to read the summary.];parbreak()}
    }
  }
  let ethics-fields()={
    field([Ethics approval:],safe("ethics"))
    field([Informed consent:],safe("consent"))
    field([Trial registration:],safe("trial-registration"))
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","material and methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let in-methods=false
    let ethics-done=false
    let have-ethics=("ethics","consent","trial-registration").any(k=>has(safe(k)))
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head and i>0 and not short{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    if short{[Dear Editor,];parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{
        if not ethics-done{ethics-fields();ethics-done=true}
        in-methods=false
      }
      if i!=none{
        for j in range(i){
          if j not in explicit and j not in done{
            if j==1 and have-ethics and not ethics-done{
              if not short{heading[Methods]};emit(j);ethics-fields();ethics-done=true
            }else{emit(j,head:true)}
            done.push(j)
          }
        }
        if short{[#x.body.];parbreak()}else{x}
        if i not in done{emit(i);done.push(i)}
        if i==1{in-methods=true}
      }else{
        if short and x.func()==heading{[#x.body.];parbreak()}else{x}
      }
    }
    if in-methods and not ethics-done{ethics-fields();ethics-done=true}
    for i in range(parts.len()){
      if i not in done{
        if i==1 and have-ethics and not ethics-done{
          if not short{heading[Methods]};emit(i);ethics-fields();ethics-done=true
        }else{emit(i,head:true)}
      }
    }
    if have-ethics and not ethics-done{ethics-fields()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let single-display(f,n)=f.kind in (image,table) and n!=none and number-text(n)=="1" and query(figure.where(kind:f.kind)).len()==1
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      let n=numbering(e.numbering,..e.counter.at(e.location()))
      if single-display(e,n){link(e.location(),e.supplement)}else{r}
    }else{r}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let single=single-display(f,n)
      if single{n=none}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,single:single,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ijtld-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #[appears after References.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<ijtld-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijtld-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<ijtld-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else if p.at("single",default:false){[*#p.supplement.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("ijtld-note").update(0)
      {
        show footnote:f=>{counter("ijtld-note").step();context{let n=numbering("1",counter("ijtld-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<ijtld-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<ijtld-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices(only:false)=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    capture(s("appendix"),only:only)
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material])
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{details();if named{part("cover-letter",[Cover letter])}}
  else{
    details()
    if has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract()
    capture(clean-body())
    if named and (has(s("acknowledgements")) or has(safe("funding")) or has(safe("competing-interests")) or has(s("author-contributions"))){
      heading(numbering:none,[Acknowledgements]);s("acknowledgements");parbreak()
      field([Funding:],safe("funding"));field([Conflicts of interest:],safe("competing-interests"));field([Author contributions:],s("author-contributions"))
    }else if not named{
      field([Funding:],safe("funding"));field([Conflicts of interest:],safe("competing-interests"))
    }
    field([Data availability:],safe("data-availability"))
    field([AI disclosure:],safe("ai-disclosure"))
    field([Permission to reproduce:],safe("permission-to-reproduce"))
    capture({s("tables");s("figures")},markers:false)
    refs()
    if has(s("appendix")){appendices()}
    context if query(<ijtld-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    context if query(<ijtld-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);replay(image,graphics:true);s("figure-legends")
    }
    if mode=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("supplementary")){[Supplementary data are supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
