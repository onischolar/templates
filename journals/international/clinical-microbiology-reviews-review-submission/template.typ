#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1.25in,y:1in),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:if mode in ("main","revision","complete") and g("line_numbers")!=false{"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:5pt)
  set heading(numbering:none)
  show heading.where(level:1):h=>{counter("cmr4").update(0);counter("cmr5").update(0);block(width:100%,above:lead+6pt,below:lead,sticky:true,strong(upper(h.body)))}
  show heading.where(level:2):h=>{counter("cmr4").update(0);counter("cmr5").update(0);block(width:100%,above:lead+4pt,below:lead,sticky:true,strong(h.body))}
  let end-period(h)=if number-text(h.body).ends-with("."){[]}else{[.]}
  show heading.where(level:3):h=>{counter("cmr4").update(0);counter("cmr5").update(0);[ #box(width:1em) #strong[#h.body#end-period(h) ]]}
  show heading.where(level:4):h=>{
    counter("cmr4").step();counter("cmr5").update(0)
    context [#box(width:1em)#strong[(#counter("cmr4").display("i")) #h.body#end-period(h) ]]
  }
  show heading.where(level:5):h=>{
    counter("cmr5").step()
    context [#box(width:1em)#emph[(#counter("cmr5").display("a")) #h.body#end-period(h) ]]
  }
  show table.cell: set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure: set block(above:12pt,below:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,meta.title)}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[No relevant conflicts of interest exist.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let address-rows=g("present_address").split(regex("\\s*;\\s*")).filter(has).map(x=>x.split(regex("\\s*\\|\\s*")))
  let address-for(name)=address-rows.enumerate().find(((i,parts))=>parts.len()>=2 and parts.first()==name)
  let address-mark(i)=("*","†","‡","§","¶","||").at(calc.rem(i,6))*(calc.floor(i/6)+1)
  let author-line()={
    if authors.len()>0{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){[\#]}#if address-for(a.name)!=none{address-mark(address-for(a.name).first())}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    if named{author-line()}
    pair([Running head],g("short_title"))
    if named {
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      for a in contacts{[\#Address correspondence to #a.name#if has(a.at("email",default:"")){[, #a.email]}.];parbreak()}
      if has(g("correspondence_email")) and not contacts.any(a=>a.at("email",default:"")==g("correspondence_email")){pair([Correspondence email],g("correspondence_email"))}
      pair([Postal address],g("correspondence_address"))
      for (i,row) in address-rows.enumerate(){if row.len()>=2 and authors.any(a=>a.name==row.first()){[#address-mark(i) Present address: #row.first(), #row.slice(1).join("|")];parbreak()}else{pair([Present address],row.join(": "))}}
      s("co-first-order");parbreak()
      s("author-note");parbreak()
    }
  }
  let sections()={
    field([Introduction],s("introduction"))
    oni-run-in-headings(s("body"),levels:(3,4,5))
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if mode in ("complete","main"){[is presented after the reference list.]}else{[is submitted separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false,caption-only:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table and not caption-only or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        set par.line(numbering:none) if not legends
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){
      heading(numbering:none,[Supplementary appendix])
      counter(heading).update(0)
      set heading(numbering:"A.1")
      s("appendix")
    }
  }
  let inquiry()={
    title()
    if named{author-line();field([Cover letter],s("cover-letter"))}
    field([Annotated topical outline],s("inquiry-outline"))
    field([Authors’ key references],s("inquiry-author-references"))
    field([Other investigators’ references],s("inquiry-other-references"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{author-line();s("cover-letter")}}
  else if mode=="inquiry"{inquiry()}
  else if mode=="bio-photos"{if named{title();set figure(numbering:none);s("author-photos")}}
  else if mode=="supplement"{title();supplement()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    title-page()
    if has(s("body")) or has(s("introduction")) or has(s("abstract")){
      pagebreak(weak:true)
      {set par.line(numbering:none);show outline.entry.where(level:1):set text(weight:"bold");outline(title:[TABLE OF CONTENTS],depth:5,indent:1em)}
      pagebreak(weak:true)
    }
    field([SUMMARY],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    capture(combined())
    if (named and (has(s("acknowledgements")) or has(s("author-contributions")))) or has(fund) or has(conflict-value){
      heading(numbering:none)[Acknowledgments]
      if named{s("acknowledgements");parbreak();field([Author contributions],s("author-contributions"),level:2)}
      field([Funding],fund,level:2)
      field([Conflict of interest],conflict-value,level:2)
    }
    field([Data availability],priv("data-availability"))
    field([Ethics approval],priv("ethical-statement"))
    field([AI disclosure],priv("ai-disclosure"))
    refs()
    if named{field([Author biographies],s("author-biographies"))}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,legends:true);field([Additional figure captions],s("figure-legends"))}
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    if mode!="revision"{
      context if query(<art-item>).any(x=>x.value.kind==image){{set par.line(numbering:none);pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image)}}
      if mode=="complete" and named and has(s("author-photos")){{set par.line(numbering:none);set figure(numbering:none);pagebreak(weak:true);field([Author photographs],s("author-photos"))}}
    }
    if mode=="complete"{supplement();if named{field([Cover letter],s("cover-letter"))};field([Annotated topical outline],s("inquiry-outline"));field([Authors’ key references],s("inquiry-author-references"));field([Other investigators’ references],s("inquiry-other-references"))}
    else if has(s("supplementary")) or has(s("appendix")) or has(s("supplementary-caption")){[Supplementary material is supplied separately.];parbreak()}
  }
}
