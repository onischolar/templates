#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10.5pt
  let pitch=15.75pt
  let lead=pitch - size
  let width=170.4mm
  let gutter=6mm
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,l:lead,indent:0pt)=block(width:100%,above:gap,below:gap,{
    set text(size:fs,font:font,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:indent,leading:l,spacing:l,justify:where==left)
    align(where,c)
  })
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"")!="").map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ix=a.affiliation_list.map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"")!="")
    let name=if en{if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{
      if en{[#if units.len()>1{super(str(i+1))}#name]}
      else{[#if units.len()>1{[#(i+1). ]}#name]}
    }
  }).filter(x=>x!=none).join(if en{linebreak()}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let header=context{
    let odd=calc.rem(counter(page).get().first(),2)==1
    let name=if odd{[中国临床心理学杂志]}else{[Chinese Journal of Clinical Psychology]}
    let pg=[•#counter(page).display()•]
    set text(size:8.8pt,font:face)
    grid(columns:(1fr,1fr),if odd{align(left,name)}else{align(left,pg)},if odd{align(right,pg)}else{align(right,name)})
    v(3pt)
    line(length:100%,stroke:.4pt)
  }
  let frame=(width:216mm,height:291mm,margin:(x:22.8mm,top:27mm,bottom:20mm),numbering:none,header:header,header-ascent:8mm)
  set page(..frame,columns:2)
  set columns(gutter:gutter)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote.entry(clearance:8pt,separator:line(length:30mm,stroke:.4pt),indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let front=block(width:100%,{
    row(meta.title,fs:18pt,font:zh-sans,weight:"bold",where:center,gap:14pt)
    if authors.len()>0{
      row(names(),fs:12pt,where:center,gap:5pt,l:5pt)
      if unit-line() not in (none,[],[ ],""){row([（#unit-line()）],font:zh-kai,where:center,gap:2pt,l:4pt)}
    }
    if has("abstract"){row([#strong[【摘要】] #s("abstract")],fs:9pt,gap:4pt,l:4.3pt)}
    if meta.keywords_list.len()>0{row([#strong[【关键词】] #meta.keywords_list.join("；")],fs:9pt,gap:2pt,l:4.3pt)}
    if g("classification")!="" or g("doi")!=""{
      grid(columns:(auto,1fr),row([#if g("classification")!=""{[中图分类号：#g("classification")]}],fs:8pt,gap:4pt),
        row([#if g("doi")!=""{[DOI: #g("doi")]}],fs:8pt,where:right,gap:4pt))
    }
    if g("title_en")!=""{row(g("title_en"),fs:12pt,font:latin-serif,weight:"bold",where:center,gap:6pt,l:4pt)}
    if authors.len()>0{
      if names(en:true) not in (none,[],[ ],""){row(names(en:true),font:latin-serif,where:center,gap:3pt,l:3pt)}
      if unit-line(en:true) not in (none,[],[ ],""){row(unit-line(en:true),font:latin-serif,where:center,gap:2pt,l:3pt)}
    }
    if has("abstract-en"){row([#strong[【Abstract】] #s("abstract-en")],fs:9pt,font:latin-serif,gap:3pt,l:4.3pt)}
    if meta.keywords_en_list.len()>0{row([#strong[【Key words】] #meta.keywords_en_list.join("; ")],fs:9pt,font:latin-serif,gap:2pt,l:4.3pt)}
  })
  let notes=if not blind and (g("funding")!="" or g("correspondence")!="" or authors.any(a=>a.at("email",default:"")!="")){
    block(width:100%,{
      let em=authors.map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
      if g("funding")!="" or g("correspondence")!="" or em.len()>0{
        line(length:30mm,stroke:.4pt)
        if g("funding")!=""{row([#strong[【基金项目】] #g("funding")],fs:8pt,gap:0pt,l:4pt)}
        if g("correspondence")!=""{row([通信作者：#g("correspondence")],fs:8pt,gap:0pt,l:4pt)}
        else if em.len()>0{row([E-mail: #em.join("；")],fs:8pt,gap:0pt,l:4pt)}
      }
    })
  }else{[]}
  context{
    if measure(front,width:width).height+measure(notes,width:(width - gutter)/2).height > 570pt{
      set page(..frame,columns:1)
      front
      notes
    }else{
      place(top,scope:"parent",float:true,clearance:12pt,front)
      if notes!=[]{place(bottom,float:true,clearance:8pt,notes)}
    }
  }
  set heading(numbering:"1.1")
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:if h.level==1{9pt}else{lead},below:lead,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      text(font:if h.level < 3{zh-sans+latin-serif}else{face},size:if h.level==1{12pt}else{size},weight:if h.level < 3{"bold"}else{"regular"},[#n#box(width:1em)[]#h.body])
    })
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set text(size:9pt,font:zh-sans+latin-serif)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:2pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.45pt}else{none}))
    show table:set text(size:8.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}else{
      let w=if f.scope=="parent" or page.columns==1{width}else{(width - gutter)/2}
      let same=t.columns.all(x=>x==auto)
      let tw=if same{w}else{measure(t,width:w).width}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("oni-table-start-"+str(no))
      show table.cell:c=>context{
        let head=c.y==0
        let here-pos=here().position()
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let second-column=page.columns>1 and f.scope!="parent" and first.x < 108mm and here-pos.x > 108mm
        let continued=head and (here-pos.page>first.page or second-column)
        let label=block(width:tw,above:0pt,below:0pt,align(center,text(size:9pt)[表#no（续）]))
        let extra=if continued{measure(label,width:tw).height+5pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(label))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.5pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      let content=block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:w).height>10*pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        f.body
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:5pt,content)}else{content}
    }
  }
  s("body")
  if g("ethics")!=""{row([伦理审查：#g("ethics")])}
  if not blind{
    if g("author_bio")!=""{row([作者贡献：#g("author_bio")])}
    if has("acknowledgements"){row([致谢：#s("acknowledgements")])}
  }
  if slots.bib_entries.len()>0 or has("bibliography"){
    block(sticky:true,row([参　考　文　献],fs:10pt,font:zh-sans,where:center,gap:lead))
    render-bib(s("bibliography"),size:9pt,leading:4.2pt,entry-spacing:4.2pt,hanging-indent:10pt)
  }
  if not blind and g("received")!=""{row([（收稿日期：#g("received")）],fs:8pt,where:right)}
  if has("appendix"){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
