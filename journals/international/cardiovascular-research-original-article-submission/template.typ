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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:24pt)
  set par.line(numbering:if mode=="main" and g("line_numbers")!=false{"1"}else{none},numbering-scope:"page",number-align:left,number-clearance:10pt)
  let secnum(..ns)=if ns.pos().len()==1{numbering("1.",..ns.pos())}else{numbering("1.1",..ns.pos())}
  set heading(numbering:secnum)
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
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research received no external funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    set par(first-line-indent:0pt)
    title()
    if named{
      let address-author=authors.find(a=>a.name==g("present_address_author"))
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a==address-author and has(g("present_address")){footnote(g("present_address"))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      pair([Group author],g("group_name"))
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      if address-author==none{pair([Present address],g("present_address"))}
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      pair([Running title],g("running_head"))
      pair([Word count],g("word_count"))
    }
  }
  let abstract-rows=(("abstract-aims",[Aims]),("abstract-methods-results",[Methods and Results]),("abstract-conclusion",[Conclusions]))
  let abstract-page()={
    set par(first-line-indent:0pt)
    if has(s("abstract")) or abstract-rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (k,l) in abstract-rows{pair(l,s(k))}
    }
    pair([Trial registration],priv("trial-registration"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    if has(fund){field([Funding],fund)}else if has(s("body")){heading(numbering:none,[Funding])}
    if named and (has(s("acknowledgements")) or has(s("author-contributions"))){heading(numbering:none,[Acknowledgements]);s("author-contributions");parbreak();s("acknowledgements");parbreak()}
    if has(conflict-value){field([Conflict of Interest],conflict-value)}else if has(s("body")){heading(numbering:none,[Conflict of Interest])}
    if has(priv("data-availability")){field([Data Availability],priv("data-availability"))}else if has(s("body")){heading(numbering:none,[Data Availability])}
    field([Declaration of AI use],priv("ai-declaration"))
    field([Translational Perspective],s("translational-perspective"))
    field([Abbreviations],s("abbreviations"))
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Materials and Methods],[Results],[Discussion],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and Methods] and e.body in ([Methods],[Materials and methods],[Study Design and Methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent","trial-registration").any(k=>has(priv(k)))){
      heading(level:if i==4{2}else{1},numbering:secnum,labels.at(i))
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
  let destination(k)=if k==table{[here — see Tables at the end.]}else{[here — see Figure Legends and the separate figure file.]}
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
  show footnote.entry:e=>context if not query(<inline-note>).any(m=>m.value==e.note.location()) and not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(p)={
    let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=number-text(p.title)).dedup()
    block(width:100%,above:4pt,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}])
  }
  let replay(kind,legends:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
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
        alt-line(p)
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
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
  let graphical()={
    show figure.where(kind:image):set figure(numbering:none)
    show figure.where(kind:image):it=>{
      let p=oni-parts(it)
      if p==none{it}else{
        align(center,p.body)
        if mode=="complete"{
          if p.title!=none and number-text(p.title)!=p.body.at("alt",default:""){field([Additional graphical abstract text (not in artwork)],p.title)}
          p.translated
          p.note
          p.footnotes
        }
      }
    }
    field([Graphical abstract],s("graphical-abstract"))
  }
  let supplement()={field([Supplementary material],s("supplementary"));field([Supplementary captions],s("supplementary-caption"))}
  if mode=="title-page"{title-page()}
  else if mode=="abstract"{abstract-page()}
  else if mode=="graphical"{graphical()}
  else if mode=="cover-letter"{title();if named{s("cover-letter")}}
  else if mode=="conflict"{title();field([Declaration of competing interests],conflict-value)}
  else if mode=="supplement"{title();appendices();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    if named{title-page()}
    let main-content=("abbreviations","body","abstract","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))) or abstract-rows.any(x=>has(s(x.first())))
    if named and main-content{pagebreak(weak:true)}
    if not named{title()}
    if mode=="complete"{abstract-page()}else if has(s("abstract")) or abstract-rows.any(x=>has(s(x.first()))){[Text abstract is submitted separately. Choose Export file → Text abstract.];parbreak()}
    capture({show footnote:f=>context{pdf.artifact([#metadata(f.location())<inline-note>]);[(#f.body)]};combined()})
    declarations()
    refs()
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,if mode=="complete"{[Figures]}else{[Figure legends]})
      replay(image,legends:mode!="complete")
      field([Additional figure captions],s("figure-legends"))
    }
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    if mode=="complete"{appendices();graphical();supplement()}
    else if has(s("appendix")) or has(s("graphical-abstract")){if has(s("appendix")){[Supplementary appendices: choose Export file → Supplementary material.];parbreak()};if has(s("graphical-abstract")){[Graphical abstract: choose Export file → Graphical abstract.];parbreak()}}
    if mode!="complete" and (has(s("supplementary")) or has(s("supplementary-caption"))){field([Supplementary captions],s("supplementary-caption"));[Supplementary material is submitted separately. Choose Export file → Supplementary material.]}
  }
}
