#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let addresses=g("author_addresses").split(";")
  let address-for(i,a)=if has(addresses.at(i,default:"")){addresses.at(i)}else{a.at("location",default:"")}
  let corresponding=g("corresponding_author_number",d:1)
  let contact=authors.at(corresponding - 1,default:none)
  let complete=g("document_part",d:"submission")=="complete"
  let info=g("conference_info",d:"IMEKO World Congress")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let header()=block(width:100%,{
    set text(font:("Times New Roman",)+latin-serif,size:8pt,top-edge:1em,bottom-edge:0pt)
    set par(justify:false,first-line-indent:0pt,leading:1pt,spacing:1pt)
    grid(columns:(30.85pt,1fr,47.61pt),column-gutter:13.9pt,align:(left+bottom,left+top,right+bottom),
      image("society-logo.png",width:30.85pt,alt:"International Measurement Confederation"),
      block(width:100%,info),
      image("congress-logo.png",width:47.61pt,alt:"IMEKO World Congress conference logo"),
    )
  })
  set page(paper:"a4",margin:(top:40mm,bottom:25mm,left:20mm,right:20mm),columns:2,header:header(),header-ascent:27pt,footer:none,numbering:none)
  set columns(gutter:6mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:14.2pt,all:true),leading:1.5pt,spacing:1.5pt)
  set heading(numbering:"I.A.1.a")
  show heading:it=>context{
    block(width:100%,above:if it.level==1{12pt}else{6pt},below:3pt,sticky:true,{
      set text(size:10pt,weight:"regular",style:if it.level>=2{"italic"}else{"normal"})
      set par(justify:false,first-line-indent:0pt)
      let n=if it.numbering!=none{counter(heading).at(it.location())}else{()}
      let label=if n.len()>0{
        let f=("I","A","1","a").at(calc.min(it.level,4)-1)
        numbering(f,n.last())+". "
      }else{""}
      if it.level==1{align(center,[#label#upper(it.body)])}
      else{pad(left:14.2pt,[#label#it.body])}
    })
  }
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  let table-notes=counter("imeko-table-note")
  let named-table=state("imeko-named-table",false)
  let mark-table-note(f,origin)=context{
    table-notes.step()
    counter(footnote).update(n=>calc.max(0,n - 1))
    context{
      let mark=numbering("a",table-notes.get().first())
      pdf.artifact([#metadata(f.location())<imeko-local-note-origin>])
      pdf.artifact([#metadata((origin:origin,mark:mark,body:f.body))<imeko-local-note>])
      super(mark)
    }
  }
  let note-list(origin)=query(<imeko-local-note>).map(x=>x.value).filter(x=>x.origin==origin)
  let print-table-notes(notes)={
    for m in notes{
      block(width:100%,above:3pt,{
        set text(size:8pt)
        set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
        [#super(m.mark) #m.body]
      })
    }
  }
  show footnote.entry:e=>context{
    if not query(<imeko-local-note-origin>).any(m=>m.value==e.note.location()){e}
  }
  show table:t=>context{
    if named-table.get(){t}else{
      let start=counter(footnote).get().first()
      {set footnote(numbering:n=>numbering("a",calc.max(1,n - start)));t}
      context{
        let finish=counter(footnote).get().first()
        if finish>start{counter(footnote).update(start)}
      }
    }
  }
  show:oni-figures.with(layout:p=>context{
    let captions={p.words;p.captions}
    if p.kind==table{
      let origin=here()
      table-notes.update(0)
      named-table.update(true)
      {
        show footnote:f=>mark-table-note(f,origin)
        captions
        p.body
      }
      named-table.update(false)
      let notes=note-list(origin)
      print-table-notes(notes)
      if p.note!=none{block(above:3.5pt,text(size:9pt,p.note))}
      if notes.len()==0{p.footnotes}
    }else{
      if p.above{captions;p.body}else{p.body;captions}
      if p.note!=none{block(above:3.5pt,text(size:9pt,p.note))}
      p.footnotes
    }
  })
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.35pt,spacing:1.35pt)
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:5pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set align(center)
  set figure(gap:5pt)
  set table(align:center+top,inset:3pt,stroke:.5pt)
  show table.cell:set text(size:9pt)
  show table.cell.where(y:0):set text(weight:"bold")
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  let front()={
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if has(meta.title){block(width:100%,align(center,text(size:24pt,meta.title)));v(11.35pt)}
    if named and authors.len()>0{
      let names=authors.enumerate().map(((i,a))=>[ #a.name#if units(a).len()>0 or i==corresponding - 1{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(",")+if i==corresponding - 1{"*"}else{""})}])
      block(width:100%,align(center,text(size:12pt,names.join(", "))))
      for (i,u) in all-units.enumerate(){
        let aa=authors.enumerate().filter(((j,a))=>u in units(a))
        let ad=aa.map(((j,a))=>address-for(j,a)).filter(has).dedup()
        let emails=aa.map(((j,a))=>a.at("email",default:"")).filter(has).dedup()
        block(width:100%,align(center,text(size:11pt,style:"italic",[#super(str(i+1)) #u#if ad.len()>0{[, #ad.join("; ")]}#if emails.len()>0{[, #emails.join("; ")]}])))
      }
      for (i,a) in authors.enumerate().filter(((i,a))=>units(a).len()==0){
        let ad=address-for(i,a)
        if has(ad) or has(a.at("email",default:"")){block(width:100%,align(center,text(size:11pt,style:"italic",[#a.name#if has(ad){[, #ad]}#if has(a.at("email",default:"")){[, #a.email]}])))}
      }
      if contact!=none and has(contact.at("email",default:"")){block(width:100%,align(center,text(size:11pt,style:"italic",[*Corresponding Author:* #contact.name, e-mail: #contact.email])))}
    }
  }
  context{
    if oni-exceeds-page(front(),columns:1,share:.62){page(columns:1,front())}
    else{place(top,scope:"parent",float:true,clearance:12pt,front())}
  }
  if named and has(s("funding")){
    block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],s("funding")))
    counter(footnote).update(0)
  }
  let unsupported(what)=text(style:"italic",[IMEKO does not accept #what in the abstract. Choose Export file → Complete manuscript to review this material.])
  if has(s("abstract")){
    {
      set text(weight:"bold")
      set par(justify:true,first-line-indent:(amount:14.2pt,all:true),leading:1.5pt,spacing:1.5pt)
      if complete{[ #emph[Abstract]— #s("abstract")]}else{
        show math.equation:it=>context{
          if it.block and it.numbering!=none{counter(math.equation).update(n=>calc.max(0,n - 1))}
          unsupported("equations")
        }
        show footnote:it=>context{
          counter(footnote).update(n=>calc.max(0,n - 1))
          pdf.artifact([#metadata(it.location())<imeko-local-note-origin>])
          unsupported("footnotes")
        }
        [ #emph[Abstract]— #s("abstract")]
      }
    }
  }
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:12pt,{
    set text(weight:"bold")
    set par(justify:true,first-line-indent:14.2pt,leading:1.5pt,spacing:1.5pt)
    [#emph[Keywords]—#meta.keywords_list.join("; ")]
  })}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("body");s("tables");s("figures")
  sec("conclusion",[Conclusions])
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Authors’ contribution])
  if named{sec("acknowledgements",[Acknowledgment])}
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.I",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:3pt,sticky:true,{
          set par(justify:false,first-line-indent:0pt)
          align(center,text(size:10pt,weight:"regular",[APPENDIX #letter. #upper(it.body)]))
        })
        show heading.where(level:2):it=>context{
          block(width:100%,above:6pt,below:3pt,sticky:true,{
            set par(justify:false,first-line-indent:0pt)
            text(size:10pt,style:"italic",weight:"regular",[#numbering(it.numbering,..counter(heading).at(it.location())) #it.body])
          })
        }
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:1.2pt,entry-spacing:1.2pt,hanging-indent:14.2pt)}else{s("bib_manual")}
  }
  sec("supplementary",[Supplementary material])
}
