#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let french=meta.at("submission_journal",default:"drp")=="dm"
  let mode = meta.at("document_mode",default:"submission")
  let named = not meta.is_blind and mode in ("submission", "complete", "title-page", "cover", "manuscript",)
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if not query(<table-note>).any(m=>m.value.loc==entry.note.location()) and (mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location())) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)}
    else if has(s("bib_manual")){s("bib_manual")}
  }
  let declarations()={
    field([CRediT authorship contribution statement],s("credit"))
    field([Author contributions],s("author-contributions"))
    field([Funding],s("funding"))
    field([Declaration of competing interests],s("conflict-of-interest"))
    field([Ethical approval],s("ethics"))
    field([Informed consent],s("consent"))
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if not french{pair([Research category],meta.at("research_category",default:"Clinical Research"))}
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    let present=meta.at("present_address",default:"")
    let owner=authors.find(a=>a.name==meta.at("present_address_author",default:""))
    if authors.len()>0{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a==owner and has(present){footnote(present)}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    if named{
      for a in authors{
        if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},[#a.name — #a.email])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone")){pair(label,meta.at(k,default:""))}
      if owner==none{pair([Present address],present)}
      field([Group authorship],s("group-authorship"))
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let groups=((if french{[Aim]}else{[Aims]}, ("abstract-background","abstract-objective")), ([Methods], ("abstract-design","abstract-methods")), ([Results], ("abstract-results",)), (if french{[Conclusion]}else{[Conclusions]}, ("abstract-discussion","abstract-conclusions")))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    counter(heading).update(0)
    set heading(numbering:"1.1")
    let numbered-field(label,value,level:1)=if has(value){heading(level:level,numbering:"1.1",label);value;parbreak()}
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let keys=("introduction","conceptual-framework","methods","results","discussion","conclusions","implications")
    let labels=([Introduction],[Conceptual framework],[Subjects, Materials and Methods],[Results],[Discussion],[Conclusions],[Implications])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==labels.at(2) and e.body in ([Methods],[Materials and Methods],[Materials and methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let merged=idx.at(3)!=none and nodes.at(idx.at(3)).body in ([Results and Discussion],[Results and discussion]) and idx.at(4)==none
    let done=()
    let extras(i)={
      if i==2{numbered-field([Ethics approval],s("anonymous-ethics"),level:2);numbered-field([Informed consent],s("anonymous-consent"),level:2)}
      if i==4{numbered-field([Strengths and limitations],s("limitations"),level:2)}
    }
    let emit(i)=if has(s(keys.at(i))) or (i==2 and ("anonymous-ethics","anonymous-consent").any(k=>has(s(k)))) or (i==4 and has(s("limitations"))){
      heading(numbering:"1.1",if french and i==2{[Methods]}else{labels.at(i)})
      s(keys.at(i));extras(i);parbreak()
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e;s(keys.at(i));extras(i);parbreak()
        if merged and i==3{s("discussion");extras(4);done.push(4)}
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}

  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table{[appears after References.]}else if mode=="complete"{[appears after References.]}else{[is supplied separately.]}]}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,footnotes:none,num:none,supplement:[Table]))<submission-art>#if not only {[Unnumbered table appears after References.]}])
    if only {
      show text:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      body
    }else{body}
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:5pt,sticky:kind==table,[#strong[#item.supplement #item.num.] #if item.title!=none {item.title}])}
      if legends{caption}else if kind==table{
        caption
        counter("local-table-note").update(0)
        context{
          {show footnote:f=>{counter("local-table-note").step();context{
            let mark=numbering("a",counter("local-table-note").get().first())
            [#super(mark)#metadata((table:i,loc:f.location(),mark:mark,body:f.body))<table-note>]
          }};item.body}
          context for note in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(note.value.mark) #note.value.body])}
        }
      }else{align(center,item.body);caption}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
      item.footnotes
    }
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let parts=if doc.func()==[].func(){doc.children}else{(doc,)}
    counter(heading).update(0)
    set heading(numbering:(..nums)=>{let n=nums.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}},supplement:[Appendix])
    let k=0
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    reset()
    if not parts.any(v=>v.func()==heading and v.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);k=1}
    for part in parts{
      if part.func()==heading and part.depth==1{k+=1;reset();part}
      else{
        let i=calc.max(k,1)
        set figure(numbering:n=>numbering("A.1",i,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i,n))])
        part
      }
    }
    parbreak()
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page"{titlepage()}
  else if mode=="highlights"{field([Highlights],s("highlights"))}
  else if mode=="graphical"{{show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art({body-part();s("tables");s("figures");appendix()},only:true)
    if mode=="figures"{replay(image);field([Additional figure captions],s("figure-legends"))}
    else{replay(table)}
  }else{
    if named{titlepage(with-declarations:false)}else if has(meta.title){block(width:100%,strong(meta.title))}
    abstract-part()
    if has(s("highlights")){if mode=="complete"{field([Highlights],s("highlights"))}else{[Highlights are submitted separately.]}}
    capture-art({body-part();s("tables");s("figures")})
    if named{declarations()}
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    if named{field([Acknowledgements],s("acknowledgements"))}
    refs()
    if has(s("appendix")){pagebreak(weak:true);capture-art(appendix())}
    replay(table)
    context{if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none,if mode=="complete"{[Figures]}else{[Figure captions]})}}
    if mode!="complete"{replay(image,legends:true)}
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    if mode=="complete"{replay(image)}
    if has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{[Supplementary material is submitted separately.]}
    }
    if has(s("graphical-abstract")){if mode=="complete"{{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}else{[Graphical abstract is submitted separately.]}}
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
