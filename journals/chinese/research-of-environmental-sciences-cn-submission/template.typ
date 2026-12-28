#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(x)=x not in (none,"",[],[ ])
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let a=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let author(a,en:false)={
    let nm=if en{
      let parts=a.name_en.split(" ")
      if parts.len()>1{upper(parts.first())+" "+parts.slice(1).join(" ")}else{a.name_en}
    }else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　　")}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#nm#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center+bottom,footer-descent:35%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:7.6pt,spacing:7.6pt)
  let row(c,fs:9pt,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:calc.max(below,.725*fs),{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:.725*fs,spacing:.725*fs,justify:false)
    align(left,c)
  })
  let tag(k,v)=if p(v){[#text(font:zh-sans,weight:"bold",k)#v]}
  let contact=if p(get("corresponding")){get("corresponding")}else{
    au.filter(a=>a.at("corresponding",default:false)).map(a=>[#a.name#if p(a.at("email",default:none)){[，E-mail: #a.email]}]).join("；")
  }
  let notes=(
    if p(get("received_date")) or p(get("revised_date")){[#tag([收稿日期：],get("received_date"))#if p(get("received_date")) and p(get("revised_date")){[　　]}#tag([修订日期：],get("revised_date"))]},
    if named and p(get("first_bio")){tag([作者简介：],get("first_bio"))},
    if named and p(contact){tag([\*责任作者：],contact)},
    if named and p(get("funding")){tag([基金项目：],get("funding"))},
    if named and p(get("funding_en")){[ #strong[Supported by] #get("funding_en")]},
  ).filter(x=>x!=none)
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  row([#meta.title#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],fs:18pt,font:zh-sans,below:8pt)
  if notes.len()>0 {counter(footnote).update(0)}
  if au.len()>0{row(au.map(a=>author(a)).join(", "),fs:12pt,font:zh-fangsong,below:3pt)}
  for (i,u) in units.enumerate(){row([#(i+1).#h(.25em)#u])}
  if au.len()>0{v(5pt)}
  if p(slot("abstract")){row(tag([摘要：],slot("abstract")),fs:10.5pt)}
  if meta.keywords_list.len()>0{row(tag([关键词：],meta.keywords_list.join("；")),fs:10.5pt)}
  if p(get("clc")) or p(get("article_number")){row([#tag([中图分类号：],get("clc"))#if p(get("clc")) and p(get("article_number")){[　　　　]}#tag([文章编号：],get("article_number"))])}
  if p(get("document_code")) or p(get("doi")){row([#tag([文献标志码：],get("document_code"))#if p(get("document_code")) and p(get("doi")){[　　　　]}#tag([DOI：],get("doi"))])}
  if p(get("title_en")){row(get("title_en"),fs:14pt,font:latin-serif,weight:"bold",above:9pt,below:6pt)}
  let en=au.filter(a=>p(a.at("name_en",default:none)))
  if en.len()>0{row(en.map(a=>author(a,en:true)).join(", "),fs:12pt,font:latin-serif)}
  for (i,u) in units.enumerate(){if p(trans(u)){row([#(i+1).#h(.25em)#trans(u)],font:latin-serif)}}
  if p(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif+zh-serif,above:5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif,below:9pt)}
  set heading(numbering:(..n)=>if n.pos().first()==0{[]}else{numbering("1.1.1.1",..n.pos())})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:7.6pt,below:7.6pt)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:image):f=>context{
    let c=f.body.fields().at("children",default:(f.body,))
    if f.caption==none{f}else{
      let tail=c.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translated={show block:b=>if b.body.func()!=align{[Fig.#h(.25em)#no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      block(width:100%,breakable:false,above:8pt,below:8pt,{
        align(center,c.first());v(4pt);f.caption
        if p(translated){align(center,text(font:latin-serif,size:9pt,translated))}
        note
      })
    }
  }
  show figure.where(kind:table):f=>context{
    let c=f.body.fields().at("children",default:(f.body,))
    let t=c.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=c.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translated={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      show block:set block(breakable:true)
      block(width:100%,sticky:true,above:8pt,below:5pt,{
        f.caption
        if p(translated){align(center,text(font:latin-serif,size:9pt,translated))}
      })
      t;note;v(8pt)
    }
  }
  set table(stroke:none,inset:(x:2.5pt,y:2pt),align:left+top)
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
  show table:t=>context{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      let n=h.children.len()
      let cells=h.children+t.children.slice(1)
      let simple=cells.len()>0 and n>0 and calc.rem(cells.len(),n)==0 and cells.all(c=>c.func()!=table.cell or (c.fields().at("colspan",default:1)==1 and c.fields().at("rowspan",default:1)==1))
      let head=table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt))
      if simple{
        let widths=range(n).map(i=>calc.max(12pt,..cells.enumerate().filter(((j,c))=>calc.rem(j,n)==i).map(((j,c))=>measure(if c.func()==table.cell{c.fields().at("body",default:c)}else{c}).width+5pt)))
        let full=widths.sum()>80mm or n>5
        let width=if full{170mm}else{80mm}
        let floor=width/n*.45
        let cols=widths.map(w=>floor+(width - floor*n)*(w/widths.sum()))
        let data=t.children.slice(1).enumerate().map(((j,c))=>{
          let body=c.fields().at("body",default:c)
          if measure(body).width+5pt>cols.at(calc.rem(j,n)){table.cell(align:left+top,body)}else{c}
        })
        block(width:width,breakable:true,table(columns:cols,align:t.align,head,..data,table.hline(stroke:.75pt)))
      }else{table(columns:t.columns,align:t.align,head,..t.children.slice(1),table.hline(stroke:.75pt))}
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1):it=>if it.body in ([前言],[引言],[绪论],[Introduction]){counter(heading).update(0)}else{it}
    slot("body")
  }
  if p(slot("appendix")){
    let appendix-content = slot("appendix")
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
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:7.6pt,below:7.6pt,text(font:zh-sans,size:10.5pt,weight:"bold")[参考文献 (References)：])
    let tr=(:)
    if p(get("translated_refs")){
      for ln in get("translated_refs").split("\n"){
        let pair=ln.split("=")
        if pair.len()>1 and pair.first()!=""{tr.insert(pair.first(),pair.slice(1).join("="))}
      }
    }
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
    if slots.bib_entries.len()>0{
      slots.at("bib_manual", default: none)
      for e in slots.bib_entries{
        grid(columns:(2em,1fr),align:left+top,column-gutter:.25em,
          if e.label!=none{e.label}else{[]},
          {
            [#par(e.body)#if e.target!=none{label(e.target)}]
            if e.lang=="zh" and p(tr.at(e.key,default:none)){text(font:latin-serif,tr.at(e.key))}
          })
      }
    }else{render-bib(slots.bibliography,size:9pt,leading:6.5pt,entry-spacing:6.5pt)}
  }
}
