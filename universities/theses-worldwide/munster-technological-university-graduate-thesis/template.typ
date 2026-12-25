#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let used(x)=x not in (none,"",[],[ ])
  let field(k,default:"")={
    let x=meta.at(k,default:default)
    if used(x){x}else{default}
  }
  let item(k)=slots.at(k,default:[])
  let has(k)=used(item(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=field("degree_type",default:"doctoral")=="doctoral"
  let degree=field("degree",default:if doctor{"Doctor of Philosophy"}else{"Master by Research"})
  let volume=field("volume")
  let date=field("submission_date")
  let bib=item("bibliography")
  let has-bib=used(bib) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(has) or has-bib
  let full=main or ("declaration","abstract","dedication","acknowledgements","preface","abbreviations","symbols").any(has)
  let leading=if field("line_spacing",default:"1.5")=="2"{15.6pt}else{8.7pt}
  let single=1.8pt
  let jump()=pagebreak(weak:true)
  let page-label(n,prefix:"")={
    if used(volume){[#(volume)-]}
    if used(prefix){[#(prefix)-]}
    str(n)
  }
  let count-format(n)=page-label(n)
  let footer(f)=context align(center,move(dx:-10mm,counter(page).display(f)))
  let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:25mm,bottom:30mm),numbering:count-format,footer-descent:5.8mm,footer:footer(count-format))
  {
    set par(leading:single,spacing:single,first-line-indent:0pt)
    align(center,{
      v(25mm)
      if used(meta.title){text(size:20pt,weight:"bold",meta.title)}
      if used(field("subtitle")){parbreak();text(size:20pt,weight:"bold",field("subtitle"))}
      if used(volume){v(8mm);[Volume #volume #if used(field("volume_total")){[of #field("volume_total")]}]}
      if used(author){
        v(18mm)
        author
        if used(field("qualifications")){[, #field("qualifications")]}
      }
      if full or used(field("degree")){
        v(15mm)
        degree
      }
      if used(field("department")){v(10mm);field("department")}
      if named and used(field("advisor")){v(10mm);[Supervisors: #field("advisor")]}
      v(1fr)
      [Submitted to Munster Technological University#if used(date){[, #date]}]
    })
  }
  if full{
    jump()
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,align(center,{
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      it
    }))
    if named and (used(author) or has("declaration")){
      title([DECLARATION])
      if has("declaration"){item("declaration")}
      else{
        [I declare that this thesis is my own work, except where otherwise acknowledged; that the research complies with the University's Code of Good Practice in Research; and that it has not been submitted for an award at any other institution or university.]
      }
      v(15mm)
      grid(columns:(auto,1fr),align:left+horizon,column-gutter:12pt,row-gutter:16pt,[Candidate signature:],move(dy:6pt,line(length:100%,stroke:.5pt)),[Date:],move(dy:6pt,line(length:100%,stroke:.5pt)))
      v(20mm)
      [I confirm, to the best of my knowledge, that the candidate has met these requirements.]
      if used(field("principal")){parbreak();field("principal")}
      v(15mm)
      grid(columns:(auto,1fr),align:left+horizon,column-gutter:12pt,row-gutter:16pt,[Principal supervisor signature:],move(dy:6pt,line(length:100%,stroke:.5pt)),[Date:],move(dy:6pt,line(length:100%,stroke:.5pt)))
      jump()
    }
    if has("abstract"){
      title([ABSTRACT])
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if used(meta.title){strong(meta.title);parbreak()}
        if used(author){author;parbreak()}
        v(8pt)
        item("abstract")
      }
      jump()
    }
    let front(k,c)=if has(k){title(c);item(k);jump()}
    if named{front("dedication",[DEDICATION]);front("acknowledgements",[ACKNOWLEDGEMENTS])}
    front("preface",[PREFACE])
    let contents(sel)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:2pt)
      outline(title:none,target:sel,depth:4,indent:18pt)
    }
    if main{
      title([TABLE OF CONTENTS],listed:false)
      contents(heading.where(outlined:true))
      jump()
    }
    let list(c,sel)=context if query(sel).len()>0{
      title(c)
      contents(sel)
      jump()
    }
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    list([LIST OF TABLES],figure.where(kind:table,outlined:true))
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("symbols",[LIST OF SYMBOLS])
    if main{
      set par(spacing:leading+6pt)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,above:if it.level==1{leading}else{leading+12pt},below:leading,sticky:true,align(left,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        if it.numbering!=none{
          context numbering(it.numbering,..counter(heading).at(it.location()))
          [ ]
        }
        it.body
      }))
      set table(align:left+top)
      set figure(gap:8pt)
      show figure:set block(above:leading,below:leading)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set text(size:10pt)
      show quote.where(block:true):set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      let start-chapter()={jump();counter(footnote).update(0)}
      let chapters(c)=for x in seq(c){
        if major(x){start-chapter()}
        x
      }
      if has("introduction"){
        if not seq(item("introduction")).any(major){start-chapter();heading(level:1)[Introduction]}
        chapters(item("introduction"))
      }
      if has("body"){chapters(item("body"))}
      if has("conclusion"){
        if not seq(item("conclusion")).any(major){start-chapter();heading(level:1)[Conclusion]}
        chapters(item("conclusion"))
      }
      if has("endnotes"){jump();title([NOTES]);item("endnotes")}
      if has-bib{
        jump()
        title([REFERENCES])
        render-bib(bib,size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if has("appendix"){
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(supplement:[Section])
        show heading.where(level:1):it=>block(width:100%,above:leading,below:leading,sticky:true,align(left,[
          Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body
        ]))
        let raw=seq(item("appendix"))
        if not raw.any(major){raw=(heading(level:1)[Supplementary Material],)+raw}
        let groups=()
        let group=()
        let encountered=false
        for x in raw{
          if major(x){
            if encountered{groups.push(group.sum());group=()}
            encountered=true
          }
          group.push(x)
        }
        if group.len()>0{groups.push(group.sum())}
        for (i,section) in groups.enumerate(){
          let letter=numbering("A",i+1)
          let fmt(n)=page-label(n,prefix:letter)
          set page(numbering:fmt,footer:footer(fmt))
          counter(page).update(1)
          jump()
          counter(footnote).update(0)
          section
        }
      }
    }
  }
}
