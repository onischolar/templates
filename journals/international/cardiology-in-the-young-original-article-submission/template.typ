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
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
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
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[None]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research received no specific grant from any funding agency, commercial or not-for-profit sectors.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let author-name(a,i)={
    let override=g("author_display_names").split(regex("\s*;\s*")).at(i,default:"")
    if has(override){override}else{
      let words=a.name.split(regex("\s+"))
      if words.len() < 2 or a.name.match(regex("^[\p{Latin} .’'–-]+$"))==none{a.name}else{
        let cut=words.position(w=>lower(w) in ("de","del","da","dos","van","von","di","du","la"))
        let end=if cut==none or cut==0{words.len() - 1}else{cut}
        let names=words.slice(0,end)
        let family=words.slice(end).join(" ")
        names.first()+(if names.len()>1{" "+names.slice(1).map(w=>w.first()+".").join(" ")+" "+family}else{" "+family})
      }
    }
  }
  let title-page()={
    title()
    if named{
      let address-author=authors.find(a=>a.name==g("present_address_author"))
      if authors.len()>0{
        authors.enumerate().map(((i,a))=>[#author-name(a,i)#if units(a).len()>0{super(units(a).map(u=>numbering("1",orgs.position(x=>x==u)+1)).join(","))}#if a==address-author and has(g("present_address")){footnote(g("present_address"))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("1",i+1)) #u];parbreak()}
      pair([Group author],g("group_name"))
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      if address-author==none{pair([Present address],g("present_address"))}
      pair([Telephone],g("correspondence_phone"))
    }
  }
  let abstract-page()={
    field([Abstract],s("abstract"))
    pair([Key words],meta.keywords_list.join("; "))
    pair([Trial registration],priv("trial-registration"))
  }
  let declarations()={
    if ("body","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))) or (named and has(s("acknowledgements"))) or has(fund) or has(conflict-value){
      heading(numbering:none,[Acknowledgements])
      if named{if has(s("acknowledgements")){s("acknowledgements");parbreak()}else if g("ack_status")=="none"{[None];parbreak()};s("author-contributions");parbreak()}
      if has(priv("ai-declaration")){pair([AI use],priv("ai-declaration"))}
      heading(numbering:none,[Financial support])
      if has(fund){fund;parbreak()}
      heading(numbering:none,[Conflicts of interest])
      if has(conflict-value){conflict-value;parbreak()}
      field([Ethical standards],if has(priv("ethical-standards")){priv("ethical-standards")}else{priv("ethics")})
    }
    field([Data availability],priv("data-availability"))
    field([Abbreviations],s("abbreviations"))
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
    field([AI use in methodology],priv("ai-methods"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Materials and Methods],[Results],[Discussion],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and Methods] and e.body in ([Methods],[Materials and methods],[Study Design and Methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent","trial-registration").any(k=>has(priv(k)))){
      heading(level:if i==4{2}else{1},numbering:none,labels.at(i))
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
  let solo-table()=query(<art-item>).filter(x=>x.value.kind==table).len()==1
  show ref:r=>context if r.element!=none and r.element.func()==figure and r.element.kind==table and r.element.supplement==[Table] and solo-table(){link(r.target,[Table])}else{r}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement#if f.kind!=table or not solo-table(){[ #n]} #destination(f.kind)])}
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
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement#if kind!=table or not solo-table(){[ #p.n]}.* #p.title])}else{p.title}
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
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"S1")
      show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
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
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let supplement()={field([Supplementary material],s("supplementary"));field([Supplementary captions],s("supplementary-caption"))}
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter")}}
  else if mode=="conflict"{title();field([Declaration of competing interests],conflict-value)}
  else if mode=="supplement"{title();appendices();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    if named{title-page()}
    let main-content=("abbreviations","body","abstract","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))) 
    if named and main-content{pagebreak(weak:true)}
    if not named{title()}
    abstract-page()
    if (has(s("abstract")) ) and ("body","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
    capture(combined())
    declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,if mode=="complete"{[Figures]}else{[Figure legends]})
      replay(image,legends:mode!="complete")
      field([Additional figure captions],s("figure-legends"))
    }
    if mode=="complete"{appendices();supplement()}
    else if has(s("appendix")){[Appendices are submitted as supplementary material. Choose Export file → Supplementary material.];parbreak()}
    if mode!="complete" and (has(s("supplementary")) or has(s("supplementary-caption"))){field([Supplementary captions],s("supplementary-caption"));[Supplementary material is submitted separately. Choose Export file → Supplementary material.]}
  }
}
