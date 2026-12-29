#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let unit(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let nums(..args)={
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  let section(k,t)=if has(s(k)){heading(numbering:none,outlined:false,t);s(k)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)}
    else{s("bib_manual")}
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:48pt,columns:2,numbering:"1",number-align:top+right)
  set columns(gutter:12pt)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:4.2mm,all:true))
  set heading(numbering:nums)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading.where(level:1):h=>align(center,smallcaps(h))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3).or(heading.where(level:4)):it=>context{
    let htext=emph[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))} #it.body:]
    [#h(4.2mm)#htext#h(.35em)]
  }
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:4.2mm,all:true),leading:1pt,spacing:1pt)
  show footnote.entry:e=>context{if not query(<excluded-abstract-note>).any(m=>m.value==e.note.location()){e}}
  let biography()=if named and (has(s("biography")) or has(s("author-biographies"))){
    heading(numbering:none,outlined:false)[Author Biographies]
    set text(size:8pt)
    set par(leading:2pt,spacing:3pt)
    show figure.where(kind:image):set figure(numbering:none)
    show figure.where(kind:image):f=>align(left,f.body)
    s("biography")
    s("author-biographies")
  }
  let supplement()={
    section("supplementary",[Supplementary Material])
  }
  let contact()=if named{
    for a in authors{
      block(width:100%,above:5pt,sticky:true,strong(a.name))
      if unit(a).len()>0{block(width:100%,unit(a).join("; "))}
      for (key,label) in (("address","Address"),("present_address","Present address"),("email","Email"),("phone","Telephone"),("fax","Fax")){
        if has(a.at(key,default:"")){block(width:100%,[#label: #a.at(key)])}
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  if mode=="supplement"{set page(columns:1);supplement();refs();return}
  if mode=="contact-details"{set page(columns:1,numbering:none);contact();return}
  if mode=="biographies"{set page(columns:1,numbering:none);biography();return}
  if has(meta.title) or authors.len()>0{
    place(top,scope:"parent",float:true,clearance:22pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if has(meta.title){block(width:100%,below:10pt,align(center,text(size:24pt,meta.title)))}
      if authors.len()>0{block(width:100%,align(center,text(size:11pt,authors.map(a=>a.name).join(", ",last:" and "))))}
    }))
  }
  if named and (authors.any(a=>unit(a).len()>0 or has(a.at("email",default:"")) or has(a.at("present_address",default:"")) or has(a.at("note",default:""))) or has(s("funding")) or has(s("author-note"))){
    footnote(numbering:n=>"",{
      if has(s("author-note")){s("author-note");parbreak()}
      for a in authors{
        let u=unit(a)
        if u.len()>0 or has(a.at("email",default:"")) or has(a.at("present_address",default:"")) or has(a.at("note",default:"")){
          [#a.name#if u.len()>0{[ is with #u.join("; ")]}#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}.]
          if has(a.at("present_address",default:"")){[ Present address: #a.present_address.]}
          if has(a.at("note",default:"")){[ #a.note]}
          parbreak()
        }
      }
      if has(s("funding")){s("funding");parbreak()}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:4.2mm,all:true))
      if mode=="main"{
        show footnote:f=>context{
          [#metadata(f.location())<excluded-abstract-note>]
          counter(footnote).update(n=>calc.max(0,n - 1))
          text(style:"italic",[ (Abstract footnote retained in the complete proof.)])
        }
        show figure:f=>pdf.artifact(block(width:100%,text(style:"italic",[Abstract artwork is not permitted; retained in the complete proof.])))
        show image:i=>pdf.artifact(block(width:100%,text(style:"italic",[Abstract image is not permitted; retained in the complete proof.])))
        show table:t=>pdf.artifact(block(width:100%,text(style:"italic",[Abstract table is not permitted; retained in the complete proof.])))
        show math.equation.where(block:true):eq=>pdf.artifact(block(width:100%,text(style:"italic",[Display equation is not permitted in the abstract; retained in the complete proof.])))
        text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")])
      }else{text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")])}
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,below:6pt,text(size:9pt,weight:"bold",[#emph[Index Terms]—#meta.keywords_list.sorted(key: lower).join(", ")]))}
  section("nomenclature",[Nomenclature])
  oni-run-in-headings(s("body"),levels:(3,4))
  section("tables",[Tables])
  section("figures",[Figures])
  if has(s("appendix")){
    let app=s("appendix")
    let pieces=if app.has("children"){app.children}else{(app,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:8pt,below:3pt,sticky:true,align(center,smallcaps([Appendix #letter.#if h.body!=[Appendix]{[ #h.body]}])))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  if named{section("acknowledgements",[Acknowledgment]);section("author-contributions",[Author Contributions]);section("competing-interests",[Competing Interests])}
  section(if named{"data-availability"}else{"data-availability-blind"},[Data Availability])
  section(if named{"ai-declaration"}else{"ai-declaration-blind"},[Declaration of AI-assisted technologies])
  refs()
  biography()
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and (authors.len()>0 or has(s("contact-details"))){pagebreak(weak:true);contact()}
  }else{
    if has(s("supplementary")){notice([Supplementary material is supplied separately.])}
    if named and (authors.len()>0 or has(s("contact-details"))){notice([Full corresponding-author contact details are supplied separately.])}
  }
}
