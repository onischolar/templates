#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind and mode!="supplement"
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.8pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:if mode not in ("supplement","figures","tables","contribution") and meta.at("line_numbers",default:true){"1"}else{none},number-align:left,numbering-scope:"document",number-clearance:12pt)
  show par.line:set text(size:8pt)
  show figure:set par.line(numbering:none)
  set footnote.entry(separator:none)
  show footnote.entry:set par.line(numbering:none)
  show ref:r=>context{
    if r.element!=none and r.element.func()==figure and r.element.kind=="oni-subfigure"{
      show regex("\\([a-z]\\)"):t=>strong(upper(t.text))
      r
    }else{r}
  }
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3).or(heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(style:"italic")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(weight:"bold",size:16pt,meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let authors-line()=if named{
    for (i,a) in authors.enumerate(){
      if i>0{[, ]}
      a.name
      if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
      if a.at("corresponding",default:false){super("*")}
    }
    parbreak()
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      pair([Correspondence],a.name)
      pair([Email],a.at("email",default:""))
    }
    pair([Present addresses],g("present_addresses"))
  }
  let narrative()={
    let b=s("body")
    let nodes=if has(b){b.at("children",default:(b,))}else{()}
    let groups=(([Introduction],"introduction",([Introduction],)),([Materials and Methods],"methods",([Materials and Methods],[Methods])),([Results],"results",([Results],)),([Discussion],"discussion",([Discussion],)),([Conclusion],"conclusion",([Conclusion],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let ethics()={
      field([Ethics approval],s(if meta.is_blind{"ethics-blind"}else{"ethics"}))
      field([Informed consent],s(if meta.is_blind{"consent-blind"}else{"consent"}))
    }
    let method-end=if idx.at(1)!=none{range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)}else{none}
    for i in range(2){if idx.at(i)==none and has(s(groups.at(i).at(1))){heading(groups.at(i).first());s(groups.at(i).at(1));parbreak();if i==1{ethics()}}}
    for (i,e) in nodes.enumerate(){
      if method-end==i{ethics()}
      e
      if i in idx{s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){ethics()}
    for i in range(2,groups.len()){if idx.at(i)==none and has(s(groups.at(i).at(1))){heading(groups.at(i).first());s(groups.at(i).at(1));parbreak()}}
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=[is included after the references.]
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or mode not in ("tables","figures","legends")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{cap;p.body}
      else{
        if not legend{
          show regex("\\([a-z]\\)"):t=>strong(upper(t.text))
          align(center,p.body)
        }
        cap
      }
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let supplemental()={
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    if has(s("appendix")){s("appendix")}
    field([Supplementary material],s("supplementary"))
  }
  if mode=="contribution"{field([Contribution to the Field Statement],s("contribution-to-field"))}
  else if mode=="supplement"{supplemental();refs()}
  else if mode in ("figures","tables"){capture({narrative();s("tables");s("figures")},source-only:true);replay(if mode=="tables"{table}else{image})}
  else{
    title()
    authors-line()
    pair([Running title],g("short_title"))
    pair([Word count],g("word_count"))
    pair([Figures],g("figure_count"))
    pair([Tables],g("table_count"))
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    pair([Trial registration],g("trial_registration"))
    {
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<inline-note>]);h(.25em,weak:true);[(#f.body)]}
      capture(narrative())
    }
    capture({s("tables");s("figures")},notices:false)
    field([Abbreviations],s("abbreviations"))
    if named{
      field([Acknowledgments],s("acknowledgements"))
      field([Author contributions],s("author-contributions"))
      field([Group members],s("group-members"))
      if has(s("funding")){field([Funding],s("funding"))}else if g("funding_status")=="none"{field([Funding],[No funding was received.])}
    }
    let coi=s(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"})
    if has(coi){field([Conflict of interest],coi)}else if g("conflict_status")=="none"{field([Conflict of interest],[The authors declare no competing interests.])}
    field([Data availability statement],s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
    field([Generative AI statement],s("ai-declaration"))
    refs()
    replay(table)
    replay(image)
    field([Figure legends],s("figure-legends"))
    if mode=="complete"{field([Contribution to the Field Statement],s("contribution-to-field"));supplemental()}
    else{
      if has(s("contribution-to-field")){block([The contribution statement is submitted separately. Select Contribution to the field.])}
      if has(s("appendix")) or has(s("supplementary")){block([Supplementary content is submitted separately. Select Supplementary material.])}
    }
  }
}
