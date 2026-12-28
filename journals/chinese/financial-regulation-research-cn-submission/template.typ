#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let pitch=18.5pt
  let chosen(a)=a.affiliation_list
  let all=authors.map(chosen).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.enumerate().map(((i,a))=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=chosen(a).map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[#sym.bracket.l#items.join(if en{[; ]}else{[；]})#sym.bracket.r]}
  }
  let row(c,fs:12pt,p:23.4pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:p - fs,spacing:p - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:524.4pt,height:737pt,margin:(top:83pt,bottom:82pt,inside:68pt,outside:45.4pt),
    header:context{
      set text(font:zh-serif,size:9pt)
      if calc.odd(here().page()){grid(columns:(1fr,3fr,1fr),align:(left,center,right),[],[金融监管研究],counter(page).display())}
      else{grid(columns:(1fr,3fr,1fr),align:(left,center,right),counter(page).display(),[金融监管研究],[])}
      line(length:100%,stroke:.5pt)
    },header-ascent:14pt,footer:none)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20pt,all:true),leading:pitch - 10pt,spacing:pitch - 10pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      if (g("funding"),g("author_bio")).any(ok){line(length:25%,stroke:.4pt)}
      if ok(g("author_bio")){row([#super("①") #g("author_bio")],fs:8.9pt,p:14.5pt)}
      if ok(g("funding")){row([#super("*") #g("funding")],fs:8.9pt,p:14.5pt)}
    }
  }
  v(49.5pt)
  row([#meta.title#if not blind and ok(g("funding")){super("*")}],fs:17pt,p:24pt,font:zh-serif,weight:"bold",at:center,below:18pt)
  row([#names()#if not blind and ok(g("author_bio")){super("①")}],fs:12pt,p:18.5pt,font:zh-fangsong,at:center)
  row(addresses(),fs:10pt,p:16pt,at:center,below:12pt)
  if ok(notes()){place(bottom,float:true,clearance:10pt,notes())}
  if ok(sl("abstract")){row([#text(font:zh-strong)[摘要：]#sl("abstract")],fs:10pt,p:16pt,font:zh-kai)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:10pt,p:16pt,font:zh-kai)}
  if ok(g("classification")){row([#text(font:zh-strong)[中图分类号：]#g("classification")],fs:10pt,p:16pt)}
  if ok(sl("abstract")) or meta.keywords_list.len()>0{v(4pt);line(length:100%,stroke:.6pt);v(4pt)}
  let body=sl("body")
  set heading(numbering:(..p)=>{
    let n=p.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("（1）",n.last())}
    else{numbering("1）",n.last())}
  })
  show heading:set text(font:zh-strong,size:13pt,weight:"regular")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:10pt)
  show heading:set par(first-line-indent:0pt,leading:pitch - 10pt,spacing:pitch - 10pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:pitch - 10pt)
  set math.equation(numbering:"(1)")
  let foot=counter(footnote)
  let circ(n)=if n<=20{numbering("①",n)}else{str(n)}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:8.9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    block(width:100%,[#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.7em)#e.note.body])
  }
  show figure.where(kind:image):set figure(supplement:[图],gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:3pt)),stroke:none,
        table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  show figure.where(kind:table):f=>{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if t.func()!=table or f.caption==none{f}else{
      block(width:100%,sticky:true,above:8pt,below:f.gap,f.caption)
      set align(center)
      show block:set block(breakable:true)
      t
      bits.slice(1).join()
      v(8pt)
    }
  }
  body
  if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],p:pitch)}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献：],fs:10pt,p:16pt,font:zh-strong,above:6pt))
    render-bib(sl("bibliography"),size:8.9pt,leading:5.6pt)
  }
  if ok(sl("appendix")){
    let appendix-content = sl("appendix")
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
  if ok(g("title_en")){block(sticky:true,row(g("title_en"),fs:10pt,p:15.3pt,font:latin-serif,weight:"bold",at:center,above:12pt,below:6pt))}
  if ok(names(en:true)){block(sticky:true,row(names(en:true),fs:9pt,p:15.3pt,font:latin-serif,at:center))}
  if ok(addresses(en:true)){block(sticky:true,row(addresses(en:true),fs:9pt,p:15.3pt,font:latin-serif,at:center))}
  if ok(sl("abstract-en")){block(sticky:meta.keywords_en_list.len()>0,row([#strong[Abstract: ]#sl("abstract-en")],fs:8.9pt,p:14.5pt,font:latin-serif))}
  if meta.keywords_en_list.len()>0{row([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],fs:8.9pt,p:14.5pt,font:latin-serif)}

}
