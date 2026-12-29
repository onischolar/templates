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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:if mode in ("main","revision") and g("line_numbers")!=false{"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:5pt)
  set heading(numbering:none)
  show heading:set text(size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]} #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure: set block(above:12pt,below:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[No relevant conflicts of interest exist.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let co-first=g("co_first_authors").split(regex("\\s*;\\s*")).filter(has)
  let matched=authors.filter(a=>co-first.contains(a.name))
  let corresponding=authors.filter(a=>a.at("corresponding",default:false))
  let author-line()={
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if matched.len()>1 and matched.any(q=>q.name==a.name){if matched.first().name==a.name{footnote(numbering:n=>"*",[These authors share first authorship.])}else{super("*")}}#if a.at("corresponding",default:false){if corresponding.first().name==a.name{footnote(numbering:n=>"†",[#corresponding.map(a=>a.name).join(", "), correspondence.])}else{super("†")}}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    if named{author-line()}
    if named{
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Reprint requests],g("reprint_address"))
      if co-first.len()>0 and (matched.len()!=co-first.len() or matched.len() < 2){pair([Co-first authors],co-first.join(", "))}
      if corresponding.len()>0{pair([Correspondence],corresponding.map(a=>a.name).join(", "))}
    }
    field([Grant or fellowship support],fund)
    field([Disclosure summary],priv("disclosure-summary"))
    field([Competing interests],conflict-value)
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  }
  let abstract-page()={
    field([Abstract],s("abstract"))
    field([Essential Points],s("essential-points"))
  }
  let sections()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let heads=nodes.enumerate().filter(((i,n))=>n.func()==heading and n.depth==1)
    if has(s("introduction")){field([Introduction],s("introduction"));field([Search strategy],s("search-strategy"));doc}
    else if heads.len()>1 and lower(heads.first().last().body.at("text",default:""))=="introduction"{
      let i=heads.at(1).first()
      nodes.slice(0,i).join();field([Search strategy],s("search-strategy"));nodes.slice(i).join()
    }else{field([Search strategy],s("search-strategy"));doc}
  }
  let combined()={sections();s("tables");s("figures")}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,alt:meaningful-alt(p.body,p.title),footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if mode in ("complete","main"){[is presented after the reference list.]}else{[is submitted separately.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,alt:(),footnotes:none))<art-item>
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
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        let alt=if p.alt.len()==0{[Alternative text is missing.]}else{p.alt.join("; ")}
        block(width:100%,above:4pt,[Alt text: #alt])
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
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{author-line();s("cover-letter")}}
  else if mode=="article-plan"{title();if named{author-line()};field([Outline],s("plan-outline"));field([Narrative],s("plan-narrative"));field([Top articles],s("plan-top-articles"));if named{field([Curriculum vitae],s("plan-cv"))};pair([Expected completion],g("completion_date"))}
  else if mode=="supplement"{title();supplement()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    title-page()
    abstract-page()
    capture(combined())
    if named{field([Acknowledgments],s("acknowledgements"))}
    field([AI disclosure],priv("ai-disclosure"))
    refs()
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,if mode=="revision"{[Table legends]}else{[Tables]});replay(table,legends:mode=="revision",caption-only:mode=="revision")}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends])
      replay(image,legends:mode=="revision");field([Additional figure captions],s("figure-legends"))
    }
    if mode=="complete"{supplement()}else if has(s("supplementary")) or has(s("supplementary-caption")) or has(s("appendix")){[Supplementary material is deposited separately in a public repository.];parbreak()}
    if mode=="complete"{
      if named{field([Cover letter],s("cover-letter"))}
      field([Outline],s("plan-outline"));field([Narrative],s("plan-narrative"));field([Top articles],s("plan-top-articles"));if named{field([Curriculum vitae],s("plan-cv"))}
      pair([Expected completion],g("completion_date"))
    }else{if has(s("cover-letter")){[Cover letter supplied separately.];parbreak()};if has(s("plan-outline")) or has(s("plan-narrative")) or has(s("plan-top-articles")) or has(s("plan-cv")){[Article plan is a separate submission.];parbreak()}}
  }
}
