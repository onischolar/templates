#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"manuscript")
  let title=m("title")
  let lang="en"
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="manuscript" and m("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.4pt))
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let author-name(a)={
    let full=a.name
    let words=full.split(" ").filter(x=>x!="")
    let family=a.at("family_name",default:"")
    if family in (none,""){family=words.at(-1,default:"")}
    if family==""{full}
    else if full==family{upper(family)}
    else if full.ends-with(" "+family){full.slice(0,full.len()-family.len())+upper(family)}
    else if full.starts-with(family+" ") or full.starts-with(family+","){upper(family)+full.slice(family.len())}
    else{full}
  }
  let title-page()={
    if has(title){block(width:100%,sticky:true,text(size:14pt,weight:"bold",title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#author-name(a)#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for a in people{
        let af=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if af.len()>0{block(width:100%,af.join("; "))}
        if has(a.at("email",default:"")){block(width:100%,[#author-name(a): #a.email])}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
    if not blind and has(m("correspondence_address")){block(width:100%,m("correspondence_address"))}
    
  }
  let abstracts()={
    if has(s("abstract")){
      block(width:100%,sticky:true,strong[Abstract])
      if mode=="manuscript"{
        show figure.where(kind:image).or(figure.where(kind:table)):f=>[\[Figures and tables are not permitted in the abstract. Their content is preserved in the Complete copy.\]]
        show table:t=>pdf.artifact([\[Tables are not permitted in the abstract. See the Complete copy.\]])
        show math.equation:e=>[\[Equations are not permitted in the abstract. See the Complete copy.\]]
        show ref:r=>[\[Cross-references are not permitted in the abstract. See the Complete copy.\]]
        s("abstract")
      }else{s("abstract")}
      parbreak()
    }
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong[Keywords:] #ks.join(", ")])}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[Appendix #counter(heading).display("A") #h.body])
      }
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
  let capture(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<acs-art>])
      if not source-only{
        block(width:100%,if f.kind==table{[\[Insert #f.supplement #n here; the table is included at the end of the manuscript.\]]}else{[\[#f.supplement #n is included in the separate Figures export.\]]})
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<acs-art>#if not source-only{block(width:100%,[\[This table is included at the end of the manuscript.\]])}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<acs-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode!="figures" or not query(<acs-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    for (i,item) in query(<acs-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or kind==table) and not legends{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:kind==table,[#strong(item.num). #item.title])}else{none}
      if kind==table and legends{cap}else if kind==table{cap;item.body}
      else if legends{cap}
      else{v(6pt);align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k)}
  let main-body()={
    section([Introduction],"introduction")
    section([Materials and Methods],"methods")
    section([Results],"results")
    section([Discussion],"discussion")
    section([Conclusion],"conclusion")
    s("body")
  }
  let source()={main-body();s("figures");s("tables");appendix()}
  let mandatory(label,v)={
    block(width:100%,sticky:true,strong(label))
    if has(v){v;parbreak()}
  }
  let statements()={
    if not blind{field([Acknowledgements],s("acknowledgements"))}
    mandatory([CRediT authorship contribution statement],if blind{none}else{s("author-contributions")})
    let ci=if blind{s("competing-interests-blind")}else{s("competing-interests")}
    mandatory([Declaration of Competing Interest],if has(ci){ci}else if m("no_competing_interests",default:false){[The authors declare no competing interests.]}else{none})
    mandatory([Ethics and Permit Approvals],s("ethics"))
    mandatory([Data Availability Statement],if blind{s("data-availability-blind")}else{s("data-availability")})
    mandatory([Funding Statement],if blind{none}else{s("funding")})
    mandatory([AI Use Statement],if has(s("ai-declaration")){s("ai-declaration")}else if m("no_ai_use",default:false){[None.]}else{none})
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:6mm)}
    else{s("bib_manual")}
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    title-page()
    replay(image)
    capture({s("abstract");source()},source-only:true)
  }else if mode=="cover-letter"{
    title-page()
    field([Cover letter],s("cover-letter"))
    if not blind and has(s("cover-letter")){v(12pt);block(width:100%,[Corresponding author signature: #line(length:45mm)])}
  }else if mode=="supplement"{
    title-page()
    field([Supplementary material],s("supplement"))
  }else{
    title-page()
    abstracts()
    if mode=="complete"{source()}else{capture(source())}
    statements()
    refs()
    if mode=="complete"{
      field([Supplementary material],s("supplement"))
      if not blind{field([Cover letter],s("cover-letter"))}
    }else{
      if has(s("supplement")){block(width:100%,[Supplementary material is included in the separate Supplement export.])}
      context if query(<acs-art>).any(v=>v.value.kind==table){replay(table)}
      context if query(<acs-art>).any(v=>v.value.kind==image){
        pagebreak(weak:true)
        heading(numbering:none,[Figure captions])
        replay(image,legends:true)
      }
    }
  }
}
