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
  let pitch=15.7pt
  let lead=pitch - size
  let width=159.2mm
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:calc.max(.24*fs,pitch - fs),spacing:lead,first-line-indent:(amount:indent,all:true),justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),header:none,numbering:"1",footer-descent:10mm)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:36mm,stroke:.4pt),clearance:8pt,indent:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let nfmt(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},text(font:zh-sans,weight:"bold",[#n#h.body]))
    })
  }
  let fund=if not blind and g("funding")!=""{footnote(numbering:n=>"*",[基金项目：#g("funding")])}else{[]}
  row([#meta.title#fund],fs:20pt,font:zh-sans,where:center,gap:10pt)
  if authors.len()>0{
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name).dedup()).flatten().dedup()
    let all=authors.enumerate().map(((i,a))=>{
      let us=a.affiliation_list.map(u=>u.name).dedup()
      let idx=if units.len()>1{us.map(u=>units.position(x=>x==u)+1).map(str).join(",")}else{none}
      let corr=g("corresponding_author")==a.name
      [#a.name#if idx!=none{super(idx)}#if corr{footnote(numbering:n=>"**",[
          通信作者：#a.name#if g("corresponding_details")!=""{[，#g("corresponding_details")]}else{
            if us.len()>0{[，#us.join("；")]}
            if a.at("email",default:"") not in (none,""){[，#a.email]}
          }
      ])}]
    }).join(h(1em))
    let bio=if g("author_bio")!=""{
      footnote(numbering:n=>"***",[作者简介：#g("author_bio")])
    }else{
      let contacts=authors.filter(a=>a.at("email",default:"") not in (none,"")).map(a=>[ #a.name：#a.email]).join("；")
      if contacts not in (none,[], ""){footnote(numbering:n=>"***",[作者信息：#contacts])}else{[]}
    }
    row([#all#if bio!=[]{h(.25em);bio}],fs:14pt,where:center,gap:7pt)
    if units.len()>0{
      row([（#if units.len()==1{units.first()}else{units.enumerate().map(((i,u))=>[#(i+1). #u]).join("；")}）],fs:10.5pt,where:center,gap:lead)
    }
  }
  counter(footnote).update(0)
  if has("abstract"){row([#strong[［摘 要］]#s("abstract")],font:zh-kai,indent:2em)}
  if meta.keywords_list.len()>0{row([#strong[［关键词］]#meta.keywords_list.join("；")],font:zh-kai,indent:2em)}
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.5pt}))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    let kids=f.body.fields().at("children",default:(f.body,))
    let t=kids.first()
    if t.func()!=table or f.caption==none{f}else{
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("sece-table-start-"+str(no))
      let same=t.columns.all(x=>x==auto)
      let tw=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let continued=head and here().page()>first.page
        let title=block(width:tw,sticky:true,above:0pt,below:4pt,align(left,text([续表],font:face,size:9pt)))
        let extra=if continued{measure(title,width:tw).height+7pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(title))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.75pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(width:100%,breakable:true,above:pitch,below:pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        f.body
      })
    }
  }
  s("body")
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
  if not blind and has("acknowledgements"){row([致谢：#s("acknowledgements")])}
  if has("bibliography") or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],font:zh-sans,weight:"bold",where:center))
    render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:18pt)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    block(sticky:true,{
      row(g("title_en"),fs:14pt,font:latin-serif,weight:"bold",where:center,gap:7pt)
    if authors.len()>0{
      let names=authors.map(a=>a.at("name_en",default:"")).filter(v=>v not in (none,""))
      if names.len()>0{row(names.join("  "),font:latin-serif,where:center,gap:4pt)}
      let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name_en",default:""))).flatten().filter(v=>v not in (none,"")).dedup()
      if units.len()>0{row([(#units.join("; "))],font:latin-serif,where:center,gap:4pt)}
    }
    })
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,indent:2em)}
  }
}
