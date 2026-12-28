#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=zh-serif
  let hei=zh-sans
  let size=10.5pt
  let pitch=18pt
  let lineblock(x,fs:10.5pt,font:cn,weight:"regular",edge:left,indent:0pt)=if x not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(leading:pitch - fs,spacing:pitch - fs,first-line-indent:(amount:indent,all:true),justify:edge==left)
      align(edge,x)
    })
  }
  let field(label,key,private:false)=if m(key)!="" and not (private and blind){lineblock([#label #m(key)])}
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  set document(title:meta.title,author:authors.map(x=>x.name))
  let margins=(210mm - 42*size)/2
  set page(paper:"a4",margin:(x:margins,y:25mm),header:none,footer:none)
  set text(font:cn,size:size,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - size,spacing:pitch - size,justify:true)
  let circle="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  show footnote.entry:e=>context {
    set text(size:9pt)
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
    [#link(e.note.location(),numbering(e.note.numbering,..counter(footnote).at(e.note.location()))) #e.note.body]
  }
  lineblock(meta.title,fs:18pt,font:cn,weight:"bold",edge:center)
  if authors.len()>0{lineblock(authors.map(x=>x.name).join("，"),edge:center)}
  if s("abstract")!=[]{lineblock([\[摘要\] #s("abstract")])}
  if meta.keywords_list.len()>0{lineblock([\[关键词\] #meta.keywords_list.join("；")])}
  field([\[中图分类号\]],"clc")
  field([\[文献标识码\]],"document_code")
  field([\[文章编号\]],"article_code")
  field([\[收稿日期\]],"submitted_on",private:true)
  field([\[基金项目\]],"funding",private:true)
  field([\[作者简介\]],"author_note",private:true)
  let seq=slots.body.at("children",default:(slots.body,))
  let first=seq.find(x=>x.func()==heading and x.depth==1)
  let intro=first!=none and first.body in ([前言],[绪论],[引言],[Introduction])
  let num(..arg)={
    let q=arg.pos()
    let v=q.last()
    if q.len()==1{let top=v - if intro{1}else{0};if top>0{numbering("一、",top)}}
    else if q.len()==2{numbering("1.",v)}
    else if q.len()==3{numbering("（1）",v)}
    else{numbering("①",v)}
  }
  set heading(numbering:num)
  show heading:t=>context {
    let n=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and t.body==first.body){
      block(sticky:true,above:if t.depth==1{8pt}else{3pt},below:if t.depth==1{4pt}else{2pt},
        lineblock([#n #t.body],fs:if t.depth==1{14pt}else{size},font:if t.depth==1{zh-fangsong}else if t.depth==2{hei}else{cn},
          weight:if t.depth==2{"bold"}else{"regular"},edge:if t.depth==1{center}else{left},indent:if t.depth==1{0pt}else{2em}))
    }
  }
  let bodyflow()={
    let i=0
    while i < seq.len(){
      let h0=seq.at(i)
      if h0.func()==heading and h0.depth==3{
        let j=i+1
        while j < seq.len() and seq.at(j).func() in (parbreak,[ ].func(),metadata){j+=1}
        let x=seq.at(j,default:none)
        if x==none or x.func() in (heading,figure,list,enum,block,math.equation){h0;i+=1}
        else{
          let k=j
          while k < seq.len() and not (seq.at(k).func() in (parbreak,heading,figure,list,enum,block,math.equation)){k+=1}
          box(width:0pt,height:0pt,hide(h0))
          for anchor in seq.slice(i+1,j).filter(z=>z.func()==metadata){anchor}
          context par([#numbering(num,..counter(heading).get())#h0.body#h(1em)#seq.slice(j,k).join()])
          i=k
        }
      }else{h0;i+=1}
    }
  }
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:size,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  set table(stroke:none,inset:(x:2.1pt,y:2.4pt),align:center)
  show table:set text(size:size,font:cn)
  show table:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
  let source(k,n)=m(k).split("\n").map(l=>l.split("｜")).find(q=>q.len()==2 and q.first()==str(n))
  let fig-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  show figure:f=>{
    if f.kind in (image,table){
      let tab=f.kind==table
      let seq=f.body.at("children",default:())
      let paired=tab and seq.len()==2 and seq.first().func()==table
      show block.where(above:.35em):v=>if not paired or v.body.func()==align{v}
      show table:tt=>{
        let b=tt.children.at(0,default:none)
        if b!=none and b.func()==table.header and not tt.children.any(g=>g.func()==table.hline){
          let digits(x)={
            let raw(v)=if v.func()==text{v.text}else if v.has("body"){raw(v.body)}else if v.has("children"){v.children.map(raw).join("")}else{""}
            let r=raw(x)
            if r.match(regex("^[+\\-]?[0-9]{1,8}[.][0-9]{1,7}$"))!=none{
              let y=str(calc.round(float(r),digits:4)).split(".")
              let fractional=y.at(1,default:"")
              [#y.first().#fractional#("0" * calc.max(0,4 - fractional.len()))]
            }else{x}
          }
          table(columns:tt.columns,align:tt.align,table.header(table.hline(stroke:.8pt),..b.children,table.hline(stroke:.45pt)),..tt.children.slice(1).map(digits),table.hline(stroke:.8pt))
        }else{tt}
      }
      f
      context{
        let r=source(if tab{"table_source"}else{"figure_source"},fig-n(f))
        if r!=none{lineblock([资料来源：#r.last()],fs:7.5pt)}
      }
    }else{f}
  }
  bodyflow()
  if s("appendix")!=[]{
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
  if not blind and s("acknowledgements")!=[]{lineblock([致谢：#s("acknowledgements")])}
  if slots.bibliography not in (none,[]){
    block(sticky:true,lineblock([﹝参考文献﹞],weight:"bold"))
    {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)}
    let es=slots.bib_entries.enumerate().map(((i,e))=>{e.insert("label",[\[#(i+1)\]]); e})
    oni-bib-default(entries:es,leading:pitch - size,entry-spacing:pitch - size)
  }
  v(7pt,weak:true)
  if m("title_en")!=""{lineblock(m("title_en"),fs:14pt,weight:"bold",edge:center)}
  let en=authors.map(a=>a.at("name_en",default:"")).filter(z=>z!="")
  if en.len()>0{lineblock(en.join(", "),edge:center)}
  if s("abstract-en")!=[]{lineblock([Abstract: #s("abstract-en")])}
  if meta.keywords_en_list.len()>0{lineblock([Key words: #meta.keywords_en_list.join("; ")])}
  field([JEL Classification:],"jel")
}
