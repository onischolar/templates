#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=("review-copy":"complete","manuscript":"main","figures-file":"figures","tables-file":"tables").at(g("document_mode"),default:g("document_mode"))
  let separate-appendix=g("appendix_destination")=="supplement"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[
    #if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}
  ]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:7pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict=priv("competing-interests")
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let f=priv("funding")
  let fund=if has(f){f}else if g("funding_status")=="none"{[This research received no external funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      let address-author=authors.find(a=>a.name==g("present_address_author"))
      if authors.len()>0{
        let degrees=g("author_degrees").split(regex("\s*;\s*"))
        authors.enumerate().map(((i,a))=>[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a==address-author and has(g("present_address")){footnote(g("present_address"))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      pair([Group author],g("group_name"))
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      s("correspondence");parbreak()
      pair([Short title],g("short_title"))
      pair([Main text word count],g("word_count"))
      pair([Abstract word count],g("abstract_word_count"))
      if address-author==none{pair([Present address],g("present_address"))}
    }
  }
  let new-points()={
    if ("what-is-new","key-findings","adds-to-knowledge","implications").any(k=>has(s(k))){
      block(width:100%,above:12pt,below:12pt,stroke:0.6pt,inset:10pt,breakable:true,{
        heading(numbering:none)[What is new?];parbreak();s("what-is-new");parbreak()
        field([Key findings],s("key-findings"),level:2)
        field([What this adds to what is known],s("adds-to-knowledge"),level:2)
        field([What is the implication and what should change now?],s("implications"),level:2)
      })
    }
  }
  let abstract-page()={
    let rows=(("abstract-background",[Introduction or background]),("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-study-design-and-setting",[Study design and setting]),("abstract-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    pair([Trial registration],priv("trial-registration"))
    field([Plain language summary],s("plain-language-summary"))
    pair([Keywords],meta.keywords_list.join("; "))
    new-points()
  }
  let declarations()={
    field([Funding],fund)
    field([Declaration of competing interests],conflict-value)
    if named{field([CRediT author contributions],s("author-contributions"))}
    field([Data availability],priv("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the writing process],{priv("ai-declaration");if named and has(s("ai-disclosure")){if has(priv("ai-declaration")){parbreak()};s("ai-disclosure")}})
    if named{field([Acknowledgments],s("acknowledgements"))}
  }
  let method-extra()={
    field([Patient and public involvement],priv("patient-involvement"),level:2)
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Methods],[Results],[Discussion],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent","trial-registration","patient-involvement").any(k=>has(priv(k)))){
      heading(level:if i==4{2}else{1},labels.at(i))
      if i==1{method-extra()}
      s(keys.at(i))
      parbreak()
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        if i==4{set heading(level:2);e}else{e}
        if i==1{method-extra()}
        s(keys.at(i))
        parbreak()
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[here — see Tables after References.]}else{[here — see Figure captions and the separate figure file.]}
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
  let replay(kind,legends:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        counter("local-table-note").update(0)
        context {
          {show footnote:f=>{
            counter("local-table-note").step()
            context {
              let mark=numbering("a",counter("local-table-note").get().first())
              [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
            }
          };p.body}
          if p.note!=none{block(p.note)}
          context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
        }
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){
        heading(numbering:none)[Appendix A]
        counter(heading).update(1)
        part=1
      }
      for e in nodes{
        if e.func()==heading and e.depth==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let highlights()=field([Highlights],s("highlights"))
  let graphical()={show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}
  let supplement()={field([Supplementary material],s("supplementary"));field([Supplementary captions],s("supplementary-caption"))}
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{pair([Text word count],if has(g("text_word_count")){g("text_word_count")}else{g("word_count")});pair([Preprint URL],g("preprint_url"));s("cover-letter")}}
  else if mode=="highlights"{highlights()}
  else if mode=="message-file"{new-points()}
  else if mode=="graphical"{graphical()}
  else if mode=="conflict"{title();field([Declaration of competing interests],conflict-value)}
  else if mode=="supplement"{title();appendices();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({combined();if not separate-appendix{appendices()}},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    title-page()
    if ("body","what-is-new","key-findings","adds-to-knowledge","implications","plain-language-summary","abstract","abstract-background","abstract-objectives","abstract-methods","abstract-study-design-and-setting","abstract-results","abstract-discussion","abstract-conclusion","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    if mode=="complete"{highlights();graphical()}
    else{
      if has(s("highlights")){[Highlights are submitted separately. Choose Export file → Highlights.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is submitted separately. Choose Export file → Graphical abstract.];parbreak()}
    }
    capture(combined())
    declarations()
    refs()
    if mode=="complete" or not separate-appendix{capture(appendices())}
    else if has(s("appendix")){[Appendices are submitted separately. Choose Export file → Separate supplementary material.];parbreak()}
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,if mode=="complete"{[Figures]}else{[Figure captions]})
      replay(image,legends:mode!="complete")
      field([Additional figure captions],s("figure-legends"))
    }
    if mode=="complete"{supplement()}
    else if has(s("supplementary")) or has(s("supplementary-caption")){field([Supplementary captions],s("supplementary-caption"));[Supplementary material is submitted separately. Choose Export file → Supplementary material.]}
  }
}
