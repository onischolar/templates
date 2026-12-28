#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let field(k,private:false)={let v=meta.at(k,default:none);if v==none or (private and not named) {""}else{str(v)}}
 let tx(x,s:12pt,f:zh-serif)=text(font:f,size:s,top-edge:s,bottom-edge:0pt,[#x])
 let fill(x,h,a:left+top)=grid(columns:(1fr,0pt),align:a,x,box(width:0pt,height:h))
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(x:69.3pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:7.8pt,spacing:7.8pt)
 v(8.5pt)
 align(center,tx([河南师范大学本科毕业论文（设计）中期检查表],s:16pt,f:zh-strong))
 v(21pt)
 pad(left:20.8pt,tx([学院（部）：#field("college",private:true)],s:16pt))
 v(22.8pt)
 let borders=.5pt
 let header-rows=table(columns:(68.2pt,87pt,59.4pt,75.5pt,81.6pt,85pt),align:(center+horizon),stroke:borders,inset:(x:5.5pt,top:0pt,bottom:6pt),
  fill(tx([姓　　名]),37.7pt,a:center+horizon),tx(authors.join("、")),tx([学　号]),tx(field("student_id",private:true)),tx([专　业]),tx(field("major",private:true)),
  fill(tx([论文题目]),43.3pt,a:center+horizon),table.cell(colspan:5,align:left+horizon,tx(meta.title)),
 )
 block(above:0pt,below:0pt,header-rows)
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 let supplied={
  slots.body
  if (slots.bibliography not in (none,[])) {
   block(sticky:true,tx([参考文献]))
   render-bib(slots.at("bib_manual", default: none), leading: 5pt, entry-spacing: 5pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)}
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {render-appendix(slots.appendix)}
 }
 let prep=(label,value,height)=>table(columns:(1fr,),inset:(x:5.5pt,y:10.4pt),stroke:borders,
  table.cell(align:left+top,fill([#tx(label)#parbreak()#tx(value)],height)))
 block(above:0pt,below:0pt,prep([论文（设计）的进度计划：],field("schedule"),165.8pt))
 block(above:0pt,below:0pt,table(columns:(1fr,0pt),inset:(x:5.5pt,y:10.4pt),stroke:borders,
  table.cell(align:left+top,breakable:true,block(breakable:true)[#tx([已经完成的内容：])#parbreak()#supplied]),
  table.cell(inset:0pt,stroke:none,box(width:0pt,height:211.3pt)),
 ))
 pagebreak(weak:true)
 block(above:0pt,below:0pt,table(columns:(1fr,),inset:(x:5.5pt,y:10.4pt),stroke:borders,
  table.cell(align:left+top,breakable:true,block(breakable:true)[
   #tx([指导教师意见：（存在的主要问题和下一步工作意见）])#parbreak()
   #let opinion=field("advisor_opinion",private:true)
   #context{let c=if opinion!=""{tx(opinion)}else{[]};c;v(calc.max(0pt,100pt-measure(c,width:430pt).height))}
  ]),
 ))
}
