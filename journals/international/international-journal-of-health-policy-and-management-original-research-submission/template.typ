#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let named=not meta.is_blind and mode in ("complete","manuscript","title-page","supplement","cover")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:8.7pt,sticky:true,width:100%)
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:41.4pt)
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.where(kind:image):set align(center)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(kind:table):set block(sticky:true)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let end-counter=counter("ijhpm-endnotes")
  let table-counter=counter("ijhpm-table-notes")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{
    if not query(<ijhpm-note>).any(m=>m.value.loc==e.note.location()) and not query(<ijhpm-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let table-layout(p)=if p.kind==table {
    p.captions
    if p.caption!=none{v(44.25pt,weak:true)}
    p.body
    if p.note!=none{block(width:100%,p.note)}
    p.footnotes
  }else{
    let captions={p.words;p.captions}
    if p.above {captions;if p.caption!=none{v(41.4pt,weak:true)};p.body}
    else{p.body;if p.caption!=none{v(41.4pt,weak:true)};captions}
    if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  let body-piece(child)=context {
    let origin=here()
    table-counter.update(0)
    {
      show table:t=>{
        show footnote:f=>context {
          table-counter.step()
          context {
            let n=table-counter.get().first()
            [#metadata((origin:origin,n:n,loc:f.location(),body:f.body))<ijhpm-table-note>#super(numbering("a",n))]
          }
        }
        t
      }
      child
    }
    context {
      for n in query(<ijhpm-table-note>).map(m=>m.value).filter(v=>v.origin==origin) {
        block(width:100%,above:4pt,[#super(numbering("a",n.n)) #n.body])
      }
    }
  }
  let bare-table-body(value)=if has(value) {
    for child in value.at("children",default:(value,)){
      body-piece(child)
    }
  }
  show: oni-figures.with(layout:table-layout)
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let body-field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let table-groups(c,artwork:false)=if c in (none,[],[ ]) {()} else {
    let out=c.at("children",default:(c,)).fold(([],),(arr,el)=>if el.func()==parbreak{arr+([],)}else if artwork and artwork-node(el){arr+(el,[])}else{arr.slice(0,-1)+(arr.last()+el,)})
    out.filter(c=>c!=[])
  }
  let table-refs(c)=if c.func()==ref {(c.target,)}
    else if c.has("children") {c.children.map(table-refs).flatten()}
    else if c.has("body") {table-refs(c.body)}
    else if c.has("child") {table-refs(c.child)}
    else {()}
  let place-tables(body)=context {
    let chunks=table-groups(s("tables"),artwork:true)
    let paras=table-groups(body)
    let located=query(<inline-table-position>).map(m=>m.value)
    let first=chunks.enumerate().map(((i,c))=>paras.position(p=>located.any(m=>m.index==i and m.target in table-refs(p) and located.filter(v=>v.target==m.target).len()==1)))
    let put(i)={
      show figure.where(kind:table):f=>context{
        if f.has("label") {pdf.artifact([#metadata((index:i,target:f.label))<inline-table-position>])}
        f
      }
      bare-table-body(chunks.at(i))
      parbreak()
    }
    for (i,paragraph) in paras.enumerate() {
      bare-table-body(paragraph)
      parbreak()
      for j in range(chunks.len()).filter(j=>first.at(j)==i) {put(j)}
    }
    for j in range(chunks.len()).filter(j=>first.at(j)==none) {put(j)}
  }
  let title-field(label,value)={
    block(width:100%,sticky:true,strong(label))
    if has(value){value;parbreak()}
  }
  let title-page()={
    set page(paper:"us-letter",margin:(top:19.05mm,bottom:25.4mm,left:25.4mm,right:25.4mm),numbering:none)
    set text(font:latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt)
    set par(justify:true,leading:3.55pt,spacing:5pt,first-line-indent:0pt)
    pair([Manuscript Type],[Original Article])
    pair([Title of Manuscript],meta.title)
    pair([Running Title],meta.at("running_title",default:""))
    block(width:100%,sticky:true,strong[Authors’ Information])
    for a in authors {
      set par(leading:1.65pt,spacing:3pt)
      [#strong(a.name)#if a.at("corresponding",default:false){[ \* (corresponding author)]}]
      parbreak()
      pair([Affiliation],units(a).join("; "))
      pair([Email],a.at("email",default:""))
      pair([ORCID],a.at("orcid",default:""))
      if a.at("corresponding",default:false){
        pair([Phone],meta.at("correspondence_phone",default:""))
        pair([Address],meta.at("correspondence_address",default:""))
      }
      parbreak()
    }
    title-field([Disclosure of relationships and activities (ie, conflict of interests)],s("conflict-of-interest"))
    title-field([Disclosure of Artificial Intelligence (AI) Use],s("ai-disclosure"))
    title-field([Ethical issues],s("ethics"))
    title-field([Acknowledgements],s("acknowledgements"))
    title-field([Authors’ contributions],s("credit"))
    if has(s("author-contributions")){s("author-contributions");parbreak()}
    title-field([Disclaimers],s("disclaimers"))
    title-field([Source(s) of support/funding],s("funding"))
    pair([Word count],meta.at("word_count",default:""))
  }
  let abstract-part()={
    let groups=(([Background],"abstract-background"),([Methods],"abstract-methods"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions"))
    if has(s("abstract")) or groups.any(g=>has(s(g.at(1)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{pair(label,s(k))}
    }
    if has(s("implications-policy")) or has(s("implications-public")){
      heading(numbering:none)[Key Messages]
      field([Implications for Policy Makers],s("implications-policy"),level:2)
      field([Implications for Public],s("implications-public"),level:2)
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let endnote-body(body)={
    show footnote:f=>context{
      end-counter.step()
      context{
        let n=end-counter.get().first()
        [#metadata((n:n,body:f.body,loc:f.location()))<ijhpm-note>#link(label("ijhpm-note-"+str(n)),super(str(n)))]
      }
    }
    body
  }
  let endnotes()=context{
    let entries=query(<ijhpm-note>).map(m=>m.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for item in entries{
        block(width:100%,[#metadata(none)#label("ijhpm-note-"+str(item.n))#super(str(item.n)) #item.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let supplement()={
    set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
    set par.line(numbering:none)
    pair([Article title],meta.title)
    pair([Journal name],[International Journal of Health Policy and Management (IJHPM)])
    if named {
      block(width:100%,sticky:true,strong[Authors’ information])
      for a in authors{
        [#a.name#if a.at("corresponding",default:false){[\*]}]
        parbreak()
        for u in units(a){u;parbreak()}
        if a.at("corresponding",default:false){pair([Email],a.at("email",default:""))}
      }
    }
    let num=meta.at("supplement_number",default:"1")
    block(width:100%,sticky:true,[*Supplementary file #num* #if has(meta.at("supplement_title",default:"")){[ — #meta.supplement_title]}])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(heading).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
    parbreak()
    s("supplementary")
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{supplement()}
  else{
    if named{title-page()}
    set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
    set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
    set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
    set par.line(numbering:if meta.at("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
    if named{counter(page).update(1)}
    pair([Manuscript Type],[Original Article])
    pair([Title of Manuscript],meta.title)
    abstract-part()
    endnote-body(place-tables({
      body-field([Background],s("introduction"))
      if has(s("methods")) or has(s("anonymous-ethics")) {heading(numbering:none)[Methods];s("methods");parbreak()}
      body-field([Ethical Issues/Statement],s("anonymous-ethics"),level:2)
      if has(s("body")){s("body");parbreak()}
      body-field([Results],s("results"))
      body-field([Discussion],s("discussion"))
      body-field([Conclusion],s("conclusions"))
      body-field([Figures],s("figures"))
    }))
    endnotes()
    refs()
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
    }
    if mode=="complete" and named{field([Cover letter],s("cover-letter"))}
  }
}
