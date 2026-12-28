#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let aa=if meta.is_blind{()}else{meta.authors}
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:center,above:4pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
    align(pos,c)
  })
  let circ(i)=if i<=50{numbering("①",i)}else{box(stroke:.35pt,radius:50%,inset:.8pt,text(size:.7em,str(i)))}
  let anchor(i)=label("njss-note-"+str(i))
  let ec=counter("njss-note-count")
  let unnest(c)=if c.func()==footnote{unnest(c.body)}else if c.has("children"){c.children.map(unnest).join()}else{c}
  let note-show(n)={
    ec.step()
    context {
      let i=ec.get().first()
      [#metadata((i,n.body)) <njss-note>#super(link(anchor(i),circ(i)))]
    }
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom,footer-descent:19pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let star(_)=text("*")
  set footnote.entry(separator:none,indent:0pt,clearance:0pt,gap:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:e=>if e.note.numbering==star{e}else{[]}
  row([#meta.title#if not meta.is_blind and has(g("funding")){footnote(numbering:star,g("funding"))}],
    size:26pt,font:zh-strong,above:12pt,below:12pt,sticky:true)
  if aa.len()>0{row(aa.map(a=>a.name).join("　"),size:14pt,font:zh-kai,above:8pt,below:8pt)}
  {
    show footnote:n=>note-show(n)
    if has(s("abstract")){row([#text(font:zh-strong)[摘　要]#h(1em)#s("abstract")],size:9pt,font:zh-kai,pos:left)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词]#h(1em)#meta.keywords_list.join("；")],size:9pt,font:zh-kai,pos:left)}
    if aa.len()>0{
      let info=aa.map(a=>{
        let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
        [#a.name#if units.len()>0{[，#units.join("、")]}]
      }).join("；")
      row([#text(font:zh-strong)[作者简介]#h(1em)#info#if has(g("author_bio")){[，#g("author_bio")]}],font:zh-kai,size:9pt,pos:left,above:8pt,below:12pt)
    }
    let hnum(..n)={
      let a=n.pos();let i=a.last()
      if a.len()==1{numbering("一、",i)}else if a.len()==2{numbering("（一）",i)}
      else if a.len()==3{numbering("1.",i)}else{numbering("（1）",i)}
    }
    set heading(numbering:hnum)
    show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
    show heading:set block(above:8pt,below:5.25pt,sticky:true)
    show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    set figure(gap:5.25pt,placement:none)
    show figure:set block(above:8pt,below:8pt)
    show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:zh-serif,size:9pt)
    show figure.caption:set par(first-line-indent:0pt,justify:false)
    show figure.caption:set align(center)
    show figure.caption.where(position:top):set block(sticky:true)
    set table(align:left+top,inset:(x:3pt,y:2pt))
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
    set math.equation(numbering:"(1)",supplement:[式])
    if has(s("body")){s("body")}
    if has(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
    if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],pos:left)}
  }
  context {
    let ns=query(<njss-note>)
    if ns.len()>0{
      block(width:100%,sticky:true,above:12pt,below:5.25pt,text(font:zh-strong,size:9pt)[注：])
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
      for n in ns{
        let (i,b)=n.value
        par([#metadata(none)#anchor(i)#link(n.location(),circ(i))#h(.3em)#unnest(b)])
      }
    }
  }
  let entries=s("bib_entries")
  let manual=s("bib_manual")
  if entries.len()>0 or has(manual){
    block(width:100%,sticky:true,above:12pt,below:5.25pt,text(font:zh-strong,size:9pt)[参考文献：])
    let corrections=g("reference_text").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let exact=entries.map(e=>{
      let v=corrections.find(x=>x.first()==e.key)
      if v!=none{e.insert("body",text(v.last()))}
      e
    })
    if has(manual){render-bib(manual,size:9pt,leading:4.5pt)}
    if exact.len()>0{set text(size:9pt);oni-bib-default(entries:exact,mode:"grid",leading:4.5pt)}
  }
  if has(g("title_en")){row(g("title_en"),size:15pt,font:latin-serif,weight:"bold",above:15pt,below:8pt,sticky:true)}
  let en=aa.map(a=>a.at("name_en",default:"")).filter(has)
  if en.len()>0{row(en.join("　"),size:14pt,font:latin-serif,weight:"bold",sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,pos:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,pos:left)}
}
