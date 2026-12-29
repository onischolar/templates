#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let item(k)=slots.at(k,default:none)
  let merge(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{[#a#parbreak()#b]}
  let s(k)=if k=="highlights"{merge(item(k),item("key-points"))}else if k=="why-matters"{merge(item(k),item("why-does-this-paper-matter"))}else if k=="sponsor-role"{merge(item(k),item("sponsor-s-role"))}else if k=="data-availability-blind"{merge(item(k),item("anonymous-data-availability"))}else{item(k)}
  let g(k)=meta.at(k,default:"")
  let mode=("review-copy":"complete","manuscript":"main","figures-file":"figures","tables-file":"tables").at(g("document_mode"),default:g("document_mode"))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[
    #if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    #if h.level==1{strong(if h.numbering==none and upper(number-text(h.body)) in ("INTRODUCTION","METHODS","RESULTS","DISCUSSION","ACKNOWLEDGMENTS","REFERENCES","LEGENDS"){upper(number-text(h.body))}else{h.body})}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}
  ]))
  set figure(gap:6pt)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:7pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{if named and authors.len()>0{authors.map(a=>[#a.name: No conflicts to disclose]).join([; ])}else{[No conflicts to disclose]}}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research received no external funding.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[REFERENCES])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    pair([Running head],if has(g("running_head")){g("running_head")}else{g("short_title")})
    for (k,l) in (("word_count",[Manuscript words]),("abstract_word_count",[Abstract words]),("figure_count",[Figures]),("table_count",[Tables])){
      pair(l,g(k))
    }
    pair([Funding],fund)
    if named{
      if authors.len()>0{
        let degrees=g("author_degrees").split(regex(";\s*"))
        authors.enumerate().map(((i,a))=>[#a.name#if degrees.len()==authors.len() and has(degrees.at(i)){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        if degrees.len()!=authors.len(){pair([Academic degrees],g("author_degrees"))}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([X],g("correspondence_handle"))
      pair([Meeting presentation],g("meeting_presentation"))
      pair([Preprint],g("preprint_url"))
      field([Prior presentations],s("prior-presentations"))
      field([Correspondence],s("correspondence"))
    }
  }
  let abstract-page()={
    set par.line(numbering:if g("line_numbers")!=false and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:10pt)
    let rows=(("abstract-background",[Background]),("abstract-participants",[Participants and Setting]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusions]))
    if has(s("abstract")) or rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract")
      if has(s("abstract")){parbreak()}
      for (k,l) in rows{pair(l,s(k))}
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    if (named and ("acknowledgements","author-contributions","contributor-consent").any(k=>has(s(k)))) or has(conflict-value) or has(priv("sponsor-role")) or has(priv("ai-declaration")) or has(priv("data-availability")){
      heading(numbering:none,[ACKNOWLEDGMENTS])
      if named{s("acknowledgements");s("contributor-consent");field([Author Contributions],s("author-contributions"),level:2)}
      field([Data availability],priv("data-availability"),level:2)
      field([Conflict of Interest Statement],conflict-value,level:2)
      field([Sponsor's Role],priv("sponsor-role"),level:2)
      field([AI disclosure],priv("ai-declaration"),level:2)
    }
  }
  let method-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
    field([Trial registration],priv("trial-registration"),level:2)
    field([AI methods],priv("ai-methods"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let labels=([INTRODUCTION],[METHODS],[RESULTS],[DISCUSSION])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (upper(number-text(e.body))==number-text(l) or (l==[METHODS] and upper(number-text(e.body))=="MATERIALS AND METHODS") or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent","trial-registration","ai-methods").any(k=>has(priv(k)))){
      heading(numbering:none,labels.at(i))
      if i==1{method-extra()}
      s(keys.at(i))
      parbreak()
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        if i==1{method-extra()}
        s(keys.at(i))
        parbreak()
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
    s("conclusion")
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
  show footnote.entry:e=>context if not query(<inline-note>).any(m=>m.value==e.note.location()) and not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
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
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1",supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(numbering:"S1",supplement:[Supplementary Table])
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("appendix"))
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  let supplementary-source()={
    show figure:f=>context if f.kind in (image,table){pdf.artifact([#metadata((loc:f.location(),kind:f.kind))<supp-item>])}
    show selector(text).or(raw,heading,ref,table,math.equation,list,enum,quote,parbreak):none
    show footnote:f=>context pdf.artifact([#metadata(f.location())<source-note>])
    pdf.artifact({s("appendix");s("supplementary")})
  }
  show ref:r=>context{
    let x=r.element
    let extra=if x!=none and x.func()==figure{query(<supp-item>).map(m=>m.value).find(m=>m.loc==x.location())}
    if extra!=none{
      let pool=query(<supp-item>).map(m=>m.value).filter(m=>m.kind==extra.kind)
      [Supplementary #if extra.kind==table{[Table]}else{[Figure]} S#(pool.position(m=>m.loc==extra.loc)+1)]
    }else{r}
  }
  let graphic()=if has(s("graphical-abstract")){
    set figure(numbering:none)
    s("graphical-abstract")
  }
  let inline-note(f)=context{
    pdf.artifact([#metadata(f.location())<inline-note>])
    [ (#f.body)]
  }
  let key-points()=if has(s("highlights")) or has(s("why-matters")){
    block(width:100%,stroke:0.6pt,inset:12pt,[
      *Key Points*
      #parbreak()
      #let points=s("highlights")
      #let nodes=if has(points){points.at("children",default:(points,))}else{()}
      #let has-list(c)=if c==none{false}else{c.func() in (list,list.item) or c.at("children",default:()).any(has-list) or has-list(c.at("body",default:none))}
      #if has-list(points){points}else{
        let items=()
        let item=[]
        for e in nodes{if e.func()==parbreak{if has(item){items.push(item)};item=[]}else{item+=e}}
        if has(item){items.push(item)}
        list(..items)
      }
      #if has(s("why-matters")){parbreak();strong[Why does this paper matter?];parbreak();s("why-matters")}
    ])
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter");field([Conflict of Interest Statement],conflict-value)}}
  else if mode=="graphical"{graphic();field([Graphical abstract text],s("graphical-abstract-text"))}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure legends],s("figure-legends"))}
  }else{
    title-page()
    if ("body","highlights","why-matters","abstract","abstract-background","abstract-methods","abstract-participants","abstract-results","abstract-conclusion","introduction","methods","results","discussion","conclusion").any(k=>has(s(k))){pagebreak(weak:true)}
    key-points()
    abstract-page()
    {set par.line(numbering:if g("line_numbers")!=false and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:10pt);show footnote:inline-note;capture(combined())}
    declarations()
    refs()
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading(numbering:none,if mode=="complete"{[Figures]}else{[LEGENDS]})
      replay(image,legends:mode!="complete")
      field([Additional figure legends],s("figure-legends"))
    }
    if mode=="complete"{supplement();if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){heading(numbering:none,[Graphical abstract]);graphic();s("graphical-abstract-text")};if named{field([Cover letter],s("cover-letter"))}}
    if mode!="complete" and (has(s("graphical-abstract")) or has(s("graphical-abstract-text"))){[Graphical abstract is submitted separately. Choose Export file → Graphical abstract preview.];parbreak()}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-caption"))){
      supplementary-source()
      field([Supplementary captions],s("supplementary-caption"))
      [Supplementary material is submitted separately. Choose Export file → Supplementary material.]
    }
  }
}
